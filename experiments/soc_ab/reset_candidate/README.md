# 3.12 时序诊断 · rst_n 怎样进入结果寄存器使能和 SRAM 宏

2026-12-03。候选保存在这个独立目录中。对全片时序的影响须另外用相同放置或布线阶段比较。

## 从报告追到 RTL

`physical/soc_sky130hd/evidence/tt_10ns/3_2_place_iop-path-groups.txt` 在采样的路径组中记录了 272 条从 `rst_ni` 到 `npu.cmd.u_engine.u_post.u_gemm.u_npu.result_q` 的路径，最差 −19.14 ns，终点是库触发器的 DE。DE 控制本拍是否写入 D。源代码里 `result_q` 共 512 位，综合后部分高位符号扩展可以共用连接。报告中的 272 是这个检查点采到的端点数。

原版 `morphcore_sram_mmio.sv` 第 60 行规定 `tile_ready = rst_n && busy_q`，第 136 行用 `tile_valid && tile_ready` 写结果。下层 `morphcore_sram_int8_k2_core` 又在产生 `tile_valid` 时把 `rst_n` 与阵列寄存器 `core_out_valid` 相与。因此外部复位直接控制大量结果寄存器的写使能。原版已经通过 `done_q` 决定结果能否被 CPU 读取，第 108 行显示只有 `result_address && done_q` 才会读到 `result_q`。

候选让 MMIO 私有实例取得阵列已经寄存的 valid，并用 `tile_valid && busy_q` 写入 payload。原有直连 core 在默认参数下仍会在复位时屏蔽对外 valid。MMIO 的状态机维持原先对复位的优先级。若结果刚出现时复位，payload 允许写入一个软件看不到的字；STATUS 的 DONE 同拍清零，直至一次新计算完整结束才允许 CPU 读结果。这样可把 reset 从宽数据寄存器的同一拍组合路径移走。[候选差异](candidate.diff)

## 真正查过哪些连接

`cone.sh` 用 Yosys 展开项目的实际 INT8 栈和 eval6 PE，启用与 SoC 相符的双缓冲、scratch 配置。经过 `proc; flatten; opt; memory_collect; opt`，`extract.py` 在 JSON 中找到驱动 `result_q` 的触发器，从 EN 反向追踪到时序元件输出或顶层输入。

| 提取结果 | 基线 | 候选 |
| --- | --- | --- |
| RTL 逻辑 payload 位宽 | 512 | 512 |
| 唯一共享 EN | 1 | 1 |
| 布尔逻辑单元 | 3 个 `$logic_and` | 1 个 `$logic_and` |
| EN 的输入端点 | `rst_n`、寄存的 `core_out_valid`、`busy_q` | 寄存的 `core_out_valid`、`busy_q` |

这里的 3 个与门是综合中间表示中的单元，ABC 映射后可继续化简。可确定的变化是候选 EN 已经没有外部复位的组合扇入。最终 setup slack 还取决于新映射、摆放和走线。[基线扇入](results/baseline-cone.json) · [候选扇入](results/candidate-cone.json)

## 怎样检查复位交界

SiliconCrew 的本地 `run_simulation` 分别在原版和候选上跑原有 MMIO 测试和新增交界测试，共 4 次。原有 Python 模型对每次运行中的 2 次 4×4 结果作独立检查，均为 32/32。交界测试额外做了三件事。

1. 在阵列刚刚置 `core_out_valid`、控制器仍 busy 且 DONE 为 0 时拉低复位，检查请求和响应立即屏蔽。释放复位后 STATUS 为 0，尝试读结果返回错误。
2. 重写所有输入，设置所有输出均应为 2×3 + 4×5 = 26。重新启动后逐字读取 16 个结果，每个都是 26，可区分本次数据和刚刚中止的计算。
3. 对已完成结果发起新读取并拉低响应接收就绪。收到稳定的有效结果时拉低复位，确认挂起的响应被撤销，复位后再次读取旧结果返回错误。

复现时从 WSL 进入本目录执行 `bash test.sh` 和 `bash cone.sh`。前者从现有 RTL 生成隔离补丁及测试源，再运行基线和候选；后者提取并断言 EN 的实际来源。[边界测试原始日志](results/candidate-boundary.log) · [Python 黄金模型输出](results/candidate-boundary-golden.log)

## 另一个端点是 SRAM 的 rstb

在 `physical/soc_sky130hd/artifacts/reports/sky130hd/morphcore_soc/tt_10ns/5_global_place.rpt` 第 79–108 行，最小延迟路径从 `rst_ni` 到 `memory.g_bank[9].u_mem/rstb`。复位下降沿约 0.53 ns 到宏脚，库要求它至少在时钟上升沿后保持约 4.75 ns，于是 hold 裕量为 0.53 − 4.75 = −4.22 ns。此阶段时钟仍为 ideal。

这项要求可以在 `experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib` 第 1265 行开始核对。宏脚 `rstb` 的关联引脚是 `clk`。其 `hold_rising` 的 `fall_constraint` 数据在约 4.73–4.79 ns 一带，而 `rise_constraint` 小得多。RTL 行为模型以 `ce && rstb` 作为读写门控；实体宏仍须满足 Liberty 规定的两种跳变检查。顶层 12 个 bank 与 NPU scratch 宏的 reset 都需分别查看，不能只检查示例的 bank 9。

给宏上的 reset 另外准备边沿可以作为候选。先定义复位请求与禁止新访存的顺序，让控制器在 reset 切换期间停发 CE，并排空或取消已受理的操作；再评估把宏 reset 注册到下降沿，在时钟上升沿之间切换。10 ns 时钟的半周期只有 5 ns，与约 4.75 ns hold 接近。时钟偏斜、寄存器污染延迟、宏脚负载和本地 reset 走线会改变实际余量，因此需要同时复查 reset 两种跳变的 setup/hold，尤其是 CTS 后的最短路径。全片异步复位还涉及外部输入何时允许变化和如何同步释放。此次只实现、验证了结果寄存器使能候选，SRAM 候选仍需独立设计与核验。
