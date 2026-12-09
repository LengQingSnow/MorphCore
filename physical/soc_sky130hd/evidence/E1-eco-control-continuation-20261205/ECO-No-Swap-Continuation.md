# MorphCore SoC E1 无换档 ECO 续跑报告

2026-12-05（UTC+8） · SKY130HD · 起始布局密度 54.25% · 10 ns / 100 MHz

## 结果

先前完成的 1 轮加本次追加的 4 轮，共使用 5 轮预算。5 轮结束时都是 **93 条全片 TritonRoute DRC**，报表逐字节一致，均为间距违规，其中 `met1` 92 条、`li1` 1 条。原生循环保存的 3 份快照均通过连通性检查，比较的走线记录没有变化。全部轮次都未报告 `DRT-1010`。流程停在预算上限，未达到 DRC 清零条件。 [原生循环日志](native-routing.log) · [原生循环状态](native-routing-status.json) · [最终 DRC 报告](native-drc.rpt)

## 轮次和数据库恢复

上次的单步进程已经调用 `drt::step_end` 并退出，只保存了最终 ODB。本次从该 ODB 的独立副本开始，读取数据库里已有的 guide，重新做引脚访问、轨道分配和 DRT 初始化。第一次追加使用 `step_dr`，TritonRoute 完成迭代并输出 DRC 报表，单步接口没有导出请求的迭代 ODB，保护条件随即停止该进程。这一次迭代仍计入预算。 [单步追加日志](routing.log) · [单步状态](routing-status.json)

剩余 3 轮使用同一份已布线副本，再初始化一次。运行之前确认 69,020 根有 guide 的网全部已有详细走线。原生详布以 `-droute_end_iter 2` 限制内部第 0–2 轮，三轮在同一个进程内完成，逐轮导出 ODB。没有运行全局布线、移除已有走线或修改任何单元。脚本在第一条致命错误时中止，并将较上一轮增加至少 20% 且至少 10 条、或总计达到 117 条作为明显恶化的退出条件。当前 93 条对应的相邻轮触发值为 112 条。 [原生驱动](drivers/continue-native.tcl) · [停止条件](drivers/continue-native.py)

公开源码中，单步入口执行搜索修复，`step_end` 才将最终详细走线写回 OpenDB。原生 `FlexDR::main()` 循环提供每轮写回并导出快照的调试路径。本次的日志和 ODB 输出与这个差异一致。本地 `OpenROAD -version` 仍显示 `unknown`，公开主分支只用于解释机制。 [TritonRoute 源码](https://github.com/The-OpenROAD-Project/OpenROAD/blob/master/openroad/drt/src/TritonRoute.cpp) · [FlexDR 源码](https://github.com/The-OpenROAD-Project/OpenROAD/blob/master/openroad/drt/src/dr/FlexDR.cpp)

| 实验轮次 | 运行方式 | DRC 与类型 | 走线变化的网数 | ODB 连通性 | DRT-1010 |
| --- | --- | --- | --- | --- | --- |
| 原第 53 轮 | 清零基准 | 0 | — | 通过 | — |
| 1 | 上次无换档对照 | 93，均为 Metal Spacing | 24，相对清零基准 | 通过 | 未出现 |
| 2 | 本次单步追加 | 93，均为 Metal Spacing | 未取得该轮 ODB，无法测量 | 路由器完成该轮，缺少 ODB 复核 | 未出现 |
| 3 | 原生内部第 0 轮 | 93，均为 Metal Spacing | 0，相对最近已保存的第 1 轮 | 通过 | 未出现 |
| 4 | 原生内部第 1 轮 | 93，均为 Metal Spacing | 0，相对第 3 轮 | 通过 | 未出现 |
| 5 | 原生内部第 2 轮 | 93，均为 Metal Spacing | 0，相对第 4 轮 | 通过 | 未出现 |

走线比较使用从 ODB 导出的 DEF 普通网。按网比较层、显式线段端点和扩展、过孔及其他路由记录，忽略记录排序。上次只统计平面线段，得到 22 根网。本次范围扩大，同一份第 1 轮 ODB 统计为 24 根网。可读快照的 89,852 条组件记录和 69,020 根普通网的名称集合均保持一致。5 份轮次报表与最终报表的 SHA-256 均为 `e93b95a28b18d5e691a221d2ccbae90596adda31f327c85cad90829b9c918d01`，因此本次记录下来的违规类型、位置及关联对象都重复出现。 [第 1 轮几何复核](checks/round-1.json) · [第 3 轮](checks/round-3.json) · [第 4 轮](checks/round-4.json) · [第 5 轮](checks/round-5.json)

## 两根 SRAM 时钟网

`SRAM_CLK_LEAF_6_OUT14307` 实际连接 bank 4 的 `clk`，`SRAM_CLK_LEAF_7_OUT14308` 连接 bank 5 的 `clk`。以库典型条件、原始 SDC、传播时钟和同一套 OpenRCX 规则重新提取。下表的网延迟取晚到上升沿的 SRAM 接收端到达减去该网驱动端到达，两个宏之间的偏斜取 bank 5 减 bank 4。时钟分析数据保留了上升沿和下降沿的早到、晚到读数。 [基准时钟日志](timing/round-0.log) · [第 1 轮时钟日志](timing/round-1.log)

| 轮次 | 两网 met1 长度，bank 4 / 5（µm） | 两网延迟，bank 4 / 5（ps） | SRAM 时钟到达，bank 4 / 5（ns） | 两宏偏斜（ps） | 全片 setup / hold skew（ns） |
| --- | --- | --- | --- | ---: | --- |
| 原第 53 轮 | 12.86 / 17.69 | 6.690 / 7.722 | 1.853761 / 1.853515 | −0.246 | 0.889820 / 0.779051 |
| 1 | 16.62 / 20.42 | 6.683 / 7.714 | 1.855401 / 1.854999 | −0.402 | 0.891413 / 0.780645 |
| 2 | 缺少 ODB | — | — | — | — |
| 3 | 16.62 / 20.42 | 6.683 / 7.714 | 1.855401 / 1.854999 | −0.402 | 0.891413 / 0.780645 |
| 4 | 16.62 / 20.42 | 6.683 / 7.714 | 1.855401 / 1.854999 | −0.402 | 0.891413 / 0.780645 |
| 5 | 16.62 / 20.42 | 6.683 / 7.714 | 1.855401 / 1.854999 | −0.402 | 0.891413 / 0.780645 |

第 1 轮后，两根 `met1` 网分别长了 3.76 和 2.73 µm，两颗 SRAM 的最晚上升沿分别晚了 1.640 和 1.484 ps。端到端变化包含上游时钟路径。只看对应网的驱动端至负载端时延，两根网分别变化了 −0.007 和 −0.008 ps。随后三个完好快照的这些读数都一致。 [逐轮时钟数据](timing/clock-summary.json) · [第 5 轮提取日志](timing/round-5.log)

## 全局布线与详细布线的 STA 口径

| 项目 | E1 全局布线报告 | 第 53 轮清零 ODB 和本次时钟分析 |
| --- | --- | --- |
| SDC | `4_cts.sdc` | `clock.sdc`，与左侧文件的 SHA-256 相同 |
| 时钟 | `core_clock` 周期 10 ns，SDC 和阶段脚本均启用传播 | 读取同一份约束，显式执行 `set_propagated_clock [all_clocks]` |
| 互连寄生 | 用 FastRoute 全局路径和 `setRC.tcl` 的层／过孔参数运行 `estimate_parasitics -global_routing` | 用详细布线几何和 `rcx_patterns.rules` 提取 R、C 和耦合，写出并读回 SPEF |
| 库和角 | E1 SKY130HD，设计配置加入 SRAM TT 库 | SKY130HD 与同一款 SRAM 的 TT、25 °C、1.80 V Liberty，RCX 角 `X` 对应模型索引 0 |
| Setup WNS / TNS | −0.155130 ns / −7.537470 ns | −0.757948 ns / −104.481583 ns |
| Hold WNS / TNS | 此份 GRT JSON 未给出对应读数 | +0.128375 ns / 0 ns |
| 全片 setup / hold skew | 0.920386 ns / 0.810012 ns | 0.889820 ns / 0.779051 ns |

第 53 轮比 GRT 报告的 setup WNS 低 0.602818 ns。两份结果来自不同布线数据库与寄生模型，无法把这段差值单独归因于 RCX 或时钟传播。两边时钟传播都开启了。没有新对照达到 DRC 0，因此仅为已保存的对照快照提取时钟分析所需寄生，未给它们生成最终全片 WNS/TNS/Hold 对比。 [GRT 指标](../closure-screen-20261204/E1/work/logs/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns/5_1_grt.json) · [本机阶段脚本证据](timing/model-source.log) · [基准新提取结果](timing/round-0.log)

## 归档与停止状态

原第 53 轮 ODB、重启备份及原第 1 轮对照 ODB 的校验均通过。原第 53 轮 ODB 的 SHA-256 为 `0c9f87673da0222a0c21506dac493244d022f0ff3174b512e3c771330b5586ee`。原布线容器保留，Docker 状态仍为 `exited`，本次未恢复。无换档路线的最新快照和最终 ODB 保留在本报告目录。没有启动单实例换档、批量 Timing ECO 或完整重新布线。实验到此停止，等待人工确认。 [归档校验](archive-after.log) · [容器状态](runtime.log) · [原生最终 ODB](native-final.odb)
