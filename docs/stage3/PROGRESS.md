# MorphCore 整机实验记录

主线为 4×4 阵列、SKY130HD、10 ns 单时钟。这里按先后顺序记录每个阶段的输入、做法和证据。相对路径从项目根算起。教学用运行指南见 [整机实验手册](../../experiments/soc_system/README.md)。

| 阶段 | 已取得的证据 | 在哪里核对 |
| --- | --- | --- |
| 3.8.1 | Ibex 执行 RISC-V 指令、跑启动与指令测试 | `experiments/ibex_bringup/results/{checks.log,isa-tests.log}` |
| 3.8.2 | CPU 取指、数据和真实 DMA 共享总线。慢响应配置下 587 笔请求与响应对应；独立异常程序成功返回三次。扩大 SoC 地址译码后重新跑过该回归 | `experiments/system_bus/results/` |
| 3.8.3 | 地址窗口、容量、输出 SRAM 别名已定。生成器校验 11 段，C、链接器、RTL 采用同一份表。全机固件触发并恢复 6 次非法读和 1 次非法指令 | `spec/soc_map.json`、`firmware/apps/main.c` |
| 3.8.4 | SiliconCrew/Icarus 检查 UART、GPIO、Timer、中断和 DMA 寄存器，65 笔总线事务、273 项检查 | `experiments/soc_peripherals/README.md` |
| 3.8.5 | RV32IMC GCC 裸机固件真实启动，ROM 由 ELF 生成。首次完整构建 text 4284 B，data 4 B，bss 3268 B | `firmware/boot/`、`experiments/soc_system/compile.sh`、`results/boot`（位于该实验目录） |
| 3.9 | Ibex 运行 C、DMA 写 ACT/WEIGHT、NPU 执行 2×3 乘 3×5、写回 10 个数。CPU 检查 30 个有效 MAC，收 DMA/NPU 中断，并校验三种精度的点积 | `experiments/soc_system/results/boot/uart.log`、`experiments/soc_peripherals/README_npu.md` |
| 3.10 | P0 网络为 784→32→10 的真实 MNIST 模型，四种模式的完整软件测试集及固定硬件样本预期均已归档。预先选定的 3 张图片在 4 种模式上全部通过，UART 读出的 504 个整数与 12 个类别逐项一致。在导出供 Yosys 读取的 Verilog 上做了两项附加检查：传入第 9000 字节时复位后重新推理、同一次上电连续提交两张不同精度的图，均通过。Studio 的额外自绘 2 在 Mixed 模式已通过，32 个中间值和 10 个得分均一致 | `models/mnist/README.md`、`experiments/soc_system/results/`、`studio/evidence/drawn-mixed/` |
| 3.11 | 同功能算术单元的优化前后对照已跑。整机同功能基线、工作负载和物理结果单独统计 | `experiments/soc_precision/` |
| 3.12 | 13 颗硬 SRAM，完整 SoC 已进入 100 MHz 物理流程。标准单元/宏库、顶层配置、独立 DRC 规则、LVS 对照与阳性测试均留档。最终指标按物理流程签出结果更新 | `physical/soc_sky130hd/` |

## 实现中的两个实际问题

第一版裸机链接失败。编译器将局部常量数组初始化变成了 memcpy 调用，固件没有 C 运行库。测试向量改为静态只读表后，由链接器放进 ROM，固件成功启动。

RTL 仿真通过后，sv2v 转换 Ibex 缓存 RAM 配置的数组默认值时保留了一处 SystemVerilog 写法，Yosys 在 TOK_DEFAULT 处停止。Ibex 的两个端口实际都是按 IC_NUM_WAYS 拼起来的配置向量，现用相同位宽的常量复制表达式。Yosys 已越过原错误位置。两种写法都给每路送 RAM_1P_CFG_REQ_DEFAULT。

## 2026-12-03 · 从布局数据定位时序问题

基线综合保留 13 颗 SRAM。详细布局首次检查报 65 处重叠，基于失败位置做增量合法化后通过。物理阶段的原始测量要按相同层级比较。

| 对比阶段 | 基线最差 setup | 卷积流水候选 cnn_pipe 最差 setup | 路径如何变化 |
| --- | ---: | ---: | --- |
| Floorplan，10 ns | −4.78 ns | −2.55 ns | 原本经过卷积取址的串联乘加，候选的最差路径转到池化的像素地址 |
| 详细布局后，10 ns | −13.970 ns | −6.007 ns | 基线从 NPU op_q 出发；候选最差的 500 个 core 时序端点都由 Ibex 指令寄存器出发 |

第一轮修改的动机是：卷积每次要将两个坐标和通道号算成一个字节地址。旧逻辑在同一拍完成多次乘加，拆成几拍后，握手接口仍只在完整地址就绪时发起一次请求。SiliconCrew 的 CNN 与命令测试分别通过 55 个和 18 个 SRAM 字的 Python 对照。原始路径见 `physical/soc_sky130hd/evidence/cnn_pipe_10ns/3_place-path-groups.txt`。

第二轮针对池化寻址，将行首和像素起点保存为寄存器。每完成一个位置就按步长增加起点。同步 SRAM 的 rstb 在时钟上升沿有一个约 4.77 ns 的下降沿 hold 要求；候选改由下降沿寄存发起，并用 CE 在复位时取消待写操作。专门的测试将复位插进下降沿与下一次提交写入的上升沿之间，两类 SRAM 均保存旧字并能在复位后写入新字。`experiments/soc_timing/test-reset.py` 与 `reset-at-write.log` 可复查这一边界。该实验验证功能，时序裕量仍需用布局布线后的报告读取。

下一条需要核对的 CPU 路径从指令解码到寄存器堆等端点。候选启用 Ibex 上游提供的写回级和分支目标加法器，再用相同固件、物理约束与 UART 黄金数据验证。最终晶体管级 LVS 和整个核心的时序、物理检查保持待验收。

## 起始快照 · 2026-12-02

开始时 Codex 周额度剩余 85%。原约定是在额度剩余 20% 时留存续跑点。12 月 3 日第 15 轮布线期间，项目负责人取消该停止条件，并要求取消定期查询额度。现在按工程结果继续推进到 3.12 验收完成。Windows 宿主 E 起始约 18.6 GiB 可用。WSL 虚拟盘标出的容量上限不能用来推算宿主剩余空间。

## 同一帧推理的整机 PPA · 3.11

比较原版 PE 和 RTLScout 第六轮的结果时，两边烧录同一份固件，UART 输入同一帧，物理配置相同。计数从 `BOOT OK` 到 `INFER OK`。两版分别返回 32 个中间值、10 个分类得分，全部与黄金模型一致。两版都用 14,936,920 拍完成 25,408 次有效 MAC。这样先固定工作量，才能解释后面的功耗差。

| 整机指标 | 原版 | eval6 |
| --- | ---: | ---: |
| 综合后标准单元面积（µm²） | 523,290.6272 | 517,283.6160 |
| 帧内平均功耗估计（mW） | 33.33353 | 35.20313 |
| 按 10 ns 换算的每帧能量（mJ） | 4.97900 | 5.25826 |
| 直接匹配到网表的活动标注比例 | 18.97% | 21.23% |

因为两者的周期数相同，能量的计算就是平均功率乘以同一段时间。例子取原版，0.03333353 W × 14,936,920 × 10 ns ≈ 4.97900 mJ。这里使用 TT、1.8 V、25 °C 和名义 10 ns 时钟。标准单元面积减少约 1.15%，本次整机功耗估计反而升高。复查时要把没有直接匹配到的活动标注比例一起读；单 PE 的优化幅度不能直接作为整机的节省幅度。详见 [同工作负载的原始结果](../../experiments/soc_ab/results/comparison.json) 和 [复现实验](../../experiments/soc_ab/README.md)。

## 100 MHz 还差在哪里 · 3.12.2

保持 10 ns 约束，看同一流程节点的 setup WS。负数表示该节点的时序模型下，最慢数据比最晚允许的时刻迟到。时钟树综合后，基线 `tt_10ns` 为 −9.25769 ns，`cnn_pipe_10ns` 为 −3.94675 ns，`prefetch_rim_10ns` 为 −3.13284 ns，最后一项的 setup TNS 为 −888.807 ns。后两版之间还改过池化取址、CPU 选项和宏位置，因此这段总差值不能全部算到预取电路上。要观察单一布局变量，可对比相同网表的 `ibex_wb_10ns` 与 `ibex_wb_rim_10ns`，详细布局的 WS 分别为 −7.62338 与 −5.80327 ns。各版的 `3_5_place_dp.json` 和 `4_1_cts.json` 在 [物理日志目录](../../physical/soc_sky130hd/artifacts/logs/sky130hd/morphcore_soc/)。

为什么没有直接改寄存器堆？详细布局的 500 条路径中，497 条共享了指令位 17 到 rs1 读选择器的一段。四字分组确实让该地址位到 A 口数据的延迟从 3.07450 降到 2.52042 ns，但换成“任意地址位”的最差结果，反而从 4.26317 增至 4.84111 ns。模块面积还增加 4.13%。所以保留原实现并转查下游算术链。可按 [寄存器堆实验](../../experiments/soc_ab/rf_read_candidate/README.md) 从路径经过的门反查，再复核 1,193 个模块等价性分区。

对同一份预取版本，再单独改变加法器映射，详细布局的 WS 从 −4.78178 改善到 −3.26339 ns。这个数字回答“允许 ABC 重组原先固定的算术单元后，布局阶段有没有改善”。芯片能否过 100 MHz，仍由最终提取后的 setup、hold 一起判定。观察物理流程还要看拥塞落在哪里。外围摆宏版的全局布线使用 66,435 根网，两次尝试的溢出单位从 456 降到 36，剩余点集中在北侧宏边。全芯片平均有空闲资源，这一排宏边仍然可能缺少走线通道。[物理实现与原始证据](../../physical/soc_sky130hd/README.md)

## 功能与版图各查什么 · 3.12.3

* 预取版综合输入的 SHA-256 为 `9c7aff5a739641b520e39d62b9b8553d7690273fa705044f0a60cb1b68c07033`。使用这份 Verilog 运行 3 个固定样本 × 4 种精度。UART 返回的 504 个整数和 12 个类别逐项通过；传输中间复位和一次启动连续处理两个样本也通过。[12 项逐例输出](../../experiments/soc_timing/variants/prefetch/simulation/inference-checks.log) · [复位与连续推理](../../experiments/soc_timing/variants/prefetch/simulation/checks.log)
* 单颗 SRAM 已用实际 GDS 抽出晶体管连接，对经记录校正的物理参考得到 82 个外部引脚、19,572 个网、74,092 个并联归并后的器件匹配。发布方原始网表的差异也保留了。把 CLK 接到 WE 能检出坏网，把一组晶体管的指宽减半能检出 32 处参数错误。对全芯片还要检查每颗宏在顶层接了哪根线。[SRAM LVS 结果及对照](../../physical/soc_sky130hd/sram_lvs/results/verdict.json)
* 逻辑等价检查要核对 RTL、综合网表与最终网表。数字部分将 13 颗 SRAM 的数据和控制端口逐颗引出，另查宏的内部连接。软件回归证明给定程序和输入的行为；整机 LEC 必须有覆盖所有相关输出的完整证明。整机仍待最终时序、详细布线、独立 DRC、顶层 LVS 与 GDS 等结果后验收。

## 乘法器改用多拍，整机付出了什么代价

详细路径从 Ibex 的指令位出发，经过读寄存器、操作数选择和 17×17 乘加器，最后写入中间值寄存器。先保留固定的多拍指令语义，再改变每一拍做多少算术。把 `RV32MFast` 换成上游 `RV32MSlow` 后，普通 MUL 从固定 3 拍变为随数据变化的 2–33 拍，高半乘的三种指令从 4 拍变为 33 拍。除法、余数、除零、带符号溢出以及输出背压均有定向测试。[乘法器实验和原始证据](../../experiments/soc_ab/serial_m_candidate/README.md)

整机推理是否就慢了 30 多拍？看相同固件与输入的 UART 实测。12 次推理不仅类别相同，返回的字节逐个相同；每次推理的六个计数器，前后相减全是 0。从复位到最后一个串口字节，新版每次少 49 拍，差值在启动自检时已经出现。矩阵主要交给 NPU，CPU 单条乘法的延迟不能直接当作整个模型的耗时。[逐帧计数与字节对照](../../experiments/soc_ab/serial_m_candidate/simulation/vs-fast.json)

时序比较固定 ABC 映射和外围宏位置，保持 10 ns 的 SDC。Fast 版时钟树后 setup WS 为 −0.834705 ns，Slow 版阶段 JSON 为 +0.00083844 ns（0.83844 ps），TNS 从 −134.915 ns 变为 0。独立打开同一 Slow 版 CTS 数据库再估寄生，得到 setup WS −0.00589 ns、TNS −0.01530 ns，hold WS +0.00402 ns、TNS 0。两种读数都贴着时钟线，差异比肩几皮秒，所以时序判定要等最终 SPEF。此时 SRAM 时钟脚还存在最大转换时间违例，单独读取 `4_cts-slew-cap.rpt` 才能看到。[该版 CTS 报告](../../physical/soc_sky130hd/evidence/serial_m_rim_10ns/)

为把 CPU 验收和最终选用的 RTL 对上，直接从串行版导出文件取 Ibex 模块，给它接能装入各条测试程序的测试存储器。39 个 RV32UI、8 个 RV32UM、1 个 RV32UC 程序全部返回 0，另一个故意返回 93 的程序被判失败。压缩指令测试包含跨 4 KiB 页边界的取指。该组验证 CPU 的机器指令；生产固件及整机 UART 是上段的另一组验证。[48 个程序的实际退出码](../../experiments/soc_ab/serial_m_candidate/isa/results/isa.log) · [二进制及指纹清单](../../experiments/soc_ab/serial_m_candidate/isa/results/manifest.tsv)

全芯片的第一次零溢出全局路由出现在 `prefetch_rim_north_10ns`。宏、金属障碍和电源网保留，通过调整北侧逻辑的布局消除了剩余 36 个溢出单位。增量修复后全局时序仍为 WS −3.25509 ns、TNS −631.684 ns。它提供了布通全局通道的实测依据，后续串行乘法器版本沿用这项经验，对 SRAM 时钟另外处理。

## 3.12.2 · 把 100 MHz 候选从 CTS 送进详细布线

阶段报告要分清三种状态。setup WS 看这一版最慢的数据赶不赶得上下一拍。最大转换时间看某个引脚的电压边沿有多慢。全局布线溢出看一个区域里需要走的线是否多于能用的轨道。三项来自不同的检查，要分别看报告。

| 本次保留的版本或检查点 | 检查阶段 | Setup WS | Setup TNS | 最大转换时间违例 |
| --- | --- | ---: | ---: | ---: |
| `serial_m_rim_north_10ns`，分开驱动宏时钟 | CTS | +0.0523563 ns | 0 ns | 24 |
| 同版第一次完成全局布线 | GRT | +0.0574829 ns | 0 ns | 18 |
| `serial_m_rim_north_eco_10ns`，首轮数据端修复 | GRT | +0.0687628 ns | 0 ns | 1 |
| 同版最后补一只局部缓冲 | GRT | +0.0687628 ns | 0 ns | 0 |

原先几颗宏共享时钟缓冲，单颗宏的时钟引脚已有 0.221811 pF 电容。给 13 颗宏各自安排时钟缓冲后，时钟脚过慢的问题解决。全局布线又留下 13 个复位脚和 5 个数据脚。一个复位脚有 0.326692 pF，逐个用两级反相器驱动，令输出保持原来的逻辑极性。给 5 个数据脚增加局部缓冲后，报告中原来的 18 个问题消失，但 `bank0/din[11]` 又出现一次超限。复查这个实际引脚并补上缓冲，最后的 max slew、max cap、setup/hold 违例端点计数均为 0。可以用 [首轮报告](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grt-before-final-slew.json) 和 [最后的 GRT 指标](../../physical/soc_sky130hd/artifacts/logs/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns/5_1_grt.json) 对照。完整布线寄生的 STA 另记在 finish 结果。

## 3.12.3 · 为什么要检查寄存器真的采到了什么

先把冻结 RTL 放回本项目的 Yosys 流程，保留 ABC 变换前后的逻辑。重跑产生的 `1_synth.v` 和原来交给 OpenROAD 的文件逐字节相同，SHA-256 均为 `d93096c8c8f720bfa3679258e58ea61cd0376f141dee61f95272486473639086`。接着让求解器找一组输入，看看变换前后的逻辑有无不同。第一次 ABC 的输入、输出等价。第二次映射到 SKY130 标准单元时，对齐了 8,381 个寄存器与锁存器以及 13 颗 SRAM，比较 8,808 个布尔输入对应的 23,004 个输出。

第一次直接比较每个 D 脚时，求解器找到了 `u_post.output_word_q[4]`。两侧 D 一个是 1、一个是 0，但当时使能 DE 两边都是 0。查实际 Liberty，该寄存器的下一状态是 `(D & DE) | (Q & !DE)`。所以在 DE 为 0 的那拍，它们都保留旧 Q。把 3,269 个这种寄存器按库函数比较，同时逐个保留对使能、时钟及其余引脚的检查，全部输出等价。同一套检查器还在一颗真实 SRAM 的试验版中检出了故意反相的 `rsp_valid`，即它确实能识别接错的输出。[综合映射证明及使用的输入](../../physical/soc_sky130hd/evidence/serial_m_rim_north_10ns/synthesis-audit-20261203-014342/synthesis-proof-chain.json) · [反相负控的具体输出](../../physical/soc_sky130hd/evidence/probe/route-cec-20261203-015733/bit-id-result.json)

这里的综合回放使用 Yosys 做 RTL 展开和状态编码。第一段证明涵盖 ABC 映射；后续还应分开登记 RTL 到映射前状态的验证、综合网表到布线网表的验证，以及从 GDS 导线抽取的 LVS。三种比较各自使用不同的输入文件。

## 3.12.3 · 逻辑等价，但 6 个缓冲器的电源脚为什么会接错

用 SKY130 库和正式候选的 GRT 网表做逻辑对照时，发现 24 个寄存器换了驱动档位。先逐类查 Liberty 中的时钟、复位、下一状态和输出函数，再用 Yosys 对三对单元分别证明等价。全芯片比较也通过，包括原有的 13 颗 SRAM 和 8,381 个时序单元。这次连每个触发器的 D 线都可以直接比较，23,004 个输出位全部一致。[全局布线网表等价结果](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grt-cec-20261203-020311/result.json)

逻辑网表只说明引脚应该接到哪。为了查金属实际接到了哪，在同一 GRT 数据库上运行 `check_power_grid -net VDD`。13 颗 SRAM 的 vdd/vss 都有正确的网名，但 PSM 在 6 个标准单元附近报告了 `Unconnected instance .../VPWR` 和 `Shorted shape on net VDD to net VSS`。沿坐标查到 90,024 个行内单元，恰好这 6 个放在 MX 行，单元本身却是 R0。相邻标准单元行上下翻转才能共享电源轨，把缓冲器按错误的朝向摆进去，就可能把它的电源脚压在地线上。

先用独立数据库副本保持单元的左下角坐标，仅将这 6 个单元翻为 MX，重新查放置合法性和两条电源网。VDD、VSS 的报告均写明 `All shapes on net ... are connected`。这条对照把“供电有错”具体定位到了六处朝向。因为翻正后信号脚的物理坐标也变了，正式流程在增量全局布线中应用同一项修复，再进行详细布线。[六处单元名、行号和双轨检查原文](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grid-audit-20261203-020908/grid.log) · [修复前的布线网表及指标](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grt-before-row-polarity/)
## 从终端确认详细布线确实在跑

在 Ubuntu 中切到工程目录，读正式这次启动的日志。用 `tail -f` 会随着新行写入而显示；按 Ctrl+C 退出这个查看窗口，后台的路由任务继续运行。

```bash
cd /mnt/e/Workspace/OpenROAD/2_MorphCore/physical/soc_sky130hd
tail -n 12 -f evidence/serial_m_rim_north_eco_10ns/finish-from-grt-20261203-021251.log
```

`Start 10th optimization iteration` 表示进入第 10 轮。`Completing 70% with 21238 violations` 是这一轮的进度和当时的冲突数。轮末的 `[INFO DRT-0199] Number of violations = 18898.` 才是第 10 轮收尾时的数字。想事后按轮复盘，使用 `python3 route-progress.py evidence/serial_m_rim_north_eco_10ns/finish-from-grt-20261203-021251.log`。12 月 3 日 05:09，间隔 4 秒两次读取该 OpenROAD 进程的 CPU 时间，增加 11.76 秒，约等于 3 个核心同时计算。当时上一行进度已经几分钟没有更新。

第 0、5、10 轮结束的冲突数依次为 162,672、30,985、18,898。第 5 轮文件里列出了 15,659 条具体几何位置，其中 Short 列到 10,000 条。要知道该轮冲突总数，读控制台；要看哪些引脚、哪层金属挤在一起，读坐标报告。将第 5 和第 10 轮可见记录按规则、层、两端网络和完整边界框逐项匹配，发现 5,969 条原地保留，5,547 条集中在 x=1000–1200 µm、y=500–700 µm 的区域。该区域值得检查低层信号导轨和引脚可及性。两次报告列出的短路数都有截取上限，所以留存比例只适用于能逐项核实的记录。[正式 DRT 日志](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/finish-from-grt-20261203-021251.log) · [两轮坐标对照](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/detail-route-5-versus-10.json)

## 3.12.2 · 同一处为什么反复报布线冲突

看下图左边，橙框只有四个 100 × 100 µm 的格子，却集中了第 5 轮与第 10 轮都出现在原位置的 5,547 条标记。把相同坐标对应到右图，用单元与格子的实际重叠面积计算，这四格的标准单元只占各格的 18.0%～21.9%。面积占比回答“这一块摆了多少单元”，金属间距违规还取决于“哪些网要经过这里、它们要用哪一层”。因此后续优先检查该区域的 met1、met2 走线导轨和引脚，等新一轮报告出来后，用同样的坐标比变化。

![正式 100 MHz 候选的详细布线标记与布局密度对照](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/markers-5-10.png)

左图由两次路由器报告逐条配对，按相同规则、金属层、连接对象和完整包围框识别同一标记。右图读取全局布线数据库的标准单元分布，宏本体从该面积统计中排除。绘图脚本的四个位置参数依次传入第一个 DRC 报告、第二个 DRC 报告、布局面积表和输出 PNG 文件。[绘图脚本](../../physical/soc_sky130hd/render-route-region.py) · [每格面积原表](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grt-100um-area.tsv)

第 14 轮遇到另一个实际问题。08:27（北京时间），WSL 的原有交换空间耗尽，布线容器离原来 6 GiB 的上限只差约 156 MiB。为了保住已跑完的轮次，先在 E 盘承载的 Ubuntu 文件系统加了 2 GiB 临时交换空间，再把本次容器的内存限额调至 6.5 GiB。08:39 核查同一进程，3 秒内它用掉 3.04 秒 CPU，内存不足终止计数为 0。这个例子里，判断程序是否还在跑，可以同时看日志和进程两次采样。[内存读数、文件位置与回收方法](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/memory-protection.md)

### 这次问题和 100 MHz、金属层以及 RTLScout 的关系

在这套 SKY130HD 工艺中，主布线金属从 `met1` 到 `met5`，下面还有一层局部互连 `li1`。从 `li1` 上到 `met1` 经过 `mcon`，从 `met1` 上到 `met2` 经过 `via`。本次全局布线日志的 `Final congestion report` 列出 `met1` 至 `met5` 的使用率依次为 39.67%、53.50%、11.39%、15.88% 和 0.40%。这是该阶段的全片分层统计。一个引脚附近能否再放下过孔，取决于它周围的几何空间。第 10 轮坐标报告有 13,441 条可读记录，其中 11,835 条标在 `met1`。[SKY130 工艺层表](https://skywater-pdk.readthedocs.io/en/main/rules/layers.html) · [全局布线报告第 93 行](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/do-5_1_grt-20261203-021104.log) · [详细布线第 10 轮统计](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/detail-route-pass-10.json)

用户设定的 100 MHz 相当于 10 ns 周期，会影响放置、缓冲与时序修复。两条属于不同网络的金属如果相碰，把周期放宽也仍然短路。详细路由器 TritonRoute 负责为引脚分配轨道、布线并反复检查几何规则。ORFS-Agent 参与了物理流程起始参数的选择。RTLScout 更早改了计算单元的 Verilog。为核实当前正式版确实沿用其设计，直接提取冻结的 `eval6-soc.v.gz` 和串行 CPU 版 `generated/morphcore_soc.v` 的对应模块，统一行尾后从 `module` 到 `endmodule` 逐字节比较。两份 `compute_brick` 完全相同，两份 `reconfigurable_pe_multicycle` 也完全相同。[RTLScout 整机对照与输入](../../experiments/soc_ab/README.md) · [后端实用参数](../../physical/soc_sky130hd/agent-seed.mk) · [TritonRoute 模块说明](https://github.com/The-OpenROAD-Project/OpenROAD/blob/master/src/drt/README.md)

### 同一块芯片，布局利用率和每层金属利用率怎样读

先看器件放置。正式 GRT 数据库的核心面积是 3.22698 mm²，13 颗 SRAM 占 1.60327 mm²，其余标准单元占 0.646166 mm²。面积都除以整个核心后，SRAM 占 49.68%，标准单元占 20.02%。工具报告的全部实例占比为 69.71%；把 SRAM 已占的面积从分母扣掉后，标准单元利用率为 39.80%。打开实际布局图时，先认上下各五、左二右一的宏，再看中央的标准单元。[布局图](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grt-placement.png) · [正式版面积报告](../../physical/soc_sky130hd/artifacts/logs/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns/5_1_grt.json)

器件各有一个平面位置。同一对引脚之间的线可以经过多个金属层。下图按 100 × 100 µm 分格，每根网在每个格子、每一层最多计一次。独立读取 `route.guide` 的矩形并重新分格，与原始表的 1,331 个非空“格子 × 层”记录逐项一致。这些数包含局部互连层，图中展示五层主布线金属。深色表明较多网络的导轨经过该处；要查金属的实际形状和覆盖面积，等详细布线结束后查看最终几何。[原表](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grt-guides-per-100um.tsv) · [绘图脚本](../../physical/soc_sky130hd/render-layer-guides.py)

![正式候选的 met1 到 met5 全局布线导轨分布](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/grt-five-metal-layers.png)

## 3.12.2 · 第 15 轮结束，暂停后怎样决定下一步

2026 年 12 月 3 日 11:31（北京时间），用户要求当前轮次结束后先停。日志写出 `Number of violations = 9501`，第 15 轮坐标报告已落盘。路由器随即打印第 16 轮开头的 10% 和 20%，两行耗时均显示 0 秒、冲突数仍为 9,501。执行 Docker pause 后读回 `status=paused` 和 `frozen 1`，相隔 2 秒的两个 CPU 累计计数都为 6,265,260。这里用第 15 轮作为最后完整轮次。[每轮的时间和实际标记数](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/detailed-route-progress.csv)

| 完整轮次 | 详细布线违规数 | 该轮耗时 |
| --- | ---: | ---: |
| 13 | 12,916 | 1 小时 18 分 41 秒 |
| 14 | 10,991 | 1 小时 37 分 18 秒 |
| 15 | 9,501 | 1 小时 25 分 26 秒 |

第 15 轮比第 14 轮少 1,490 个，下降 13.56%。第 15 轮文件中数到 9,501 条，与控制台总数完全一致。7,223 条为 Short，2,273 条为金属间距，另外 5 条为切孔间距、切孔短路及最小孔洞规则。按层统计，met1 有 6,387 条，met2 有 2,739 条，两层合占 96.05%。最初框出的 200 × 200 µm 区域内仍有 6,356 条，占全片的 66.90%。比较第 10 轮和第 15 轮能看到的记录，满足“同规则、层、网络和完整边界框”的只有 102 条，其中 41 条在原框中。第 10 轮文件的 Short 列表曾截到 10,000 条。可以确认问题仍集中在同一片区域，同时具体冲突也在变化；不能把两份清单中无法逐条配对的记录都计作已修复。[第 15 轮原始 DRC](../../physical/soc_sky130hd/artifacts/reports/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns/5_route_drc.rpt-15.rpt) · [按层与规则统计](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/detail-route-pass-15.json) · [第 10 与 15 轮坐标对照](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/detail-route-10-versus-15.json)

下一种值得讨论的做法，是固定所有单元及宏的位置、驱动档位和 10 ns 时钟，从同一个全局布线数据库副本分别生成两套导轨。一套沿用原来的资源设置，另一套只在上述区域给 met1 和 met2 预留 20% 的容量。先比较区域内各层的导轨覆盖、全局溢出、setup/hold 和电气违规，再决定是否值得投入详细布线时间。单比较 GRT 不能得出详细 DRC 已减少的结论。停止时这个对照尚未执行。[试验设置](../../physical/soc_sky130hd/hotspot-guides.tcl) · [两套导轨的比较脚本](../../physical/soc_sky130hd/compare-hotspot-guides.py)

现场保存在暂停的容器 `morphcore-soc-serial_m_rim_north_eco_10ns-finish-from-grt-20261203-021251`；同一 Docker 引擎下用 `docker unpause` 加上这个容器名可继续。Docker/WSL 重启会丢失进程内的详细布线状态。持久化的最后一个布线数据库是 `5_1_grt.odb`，第 15 轮报告仅保存违规坐标。暂停时保留了两块 E 盘承载的临时 swap，等当前运行和后续大内存检查结束再回收。[内存与恢复记录](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/memory-protection.md)

## 3.12.2 · 热点 met1 和 met2 预留 20% 后的 GRT 实测

12 月 3 日，以同一份冻结布局、10 ns 时钟和 TT 库做两组全片全局布线。原第 15 轮容器一直暂停，CPU 计数核对保持不变。把每根网的全局线段按原热点坐标裁开后，20% 版在热点内的 met1/2 线长减少 26.18%，met3/4/5 线长增加 24.41%。有 347 根网同时缩短了低层走线、延长了上层走线。两组全片溢出都为 0；setup 最差裕量从 +53.730 ps 变成 +61.513 ps，hold 从 +49.039 ps 变成 +106.342 ps。

分流也改变了热点的余量。met5 达到容量上限的取样格从 72/841 增至 692/841，估算最大转换时间违例从 20 个引脚增至 67 个，最大电容违例从 6 个增至 17 个。两组试验都停在全局布线。是否启动详细布线留待选型，10% 预留可以作为下一次较温和的对照。[完整对照、逐层线长和原始日志](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/README.md)

## 3.12.2 · 把热点预留从 20% 调到 10%

沿用同一份冻结布局和 10 ns 约束，只补跑 10% 的全局布线，第 15 轮正式容器保持暂停。与 0% 重布对照相比，热点 met1 + met2 线长从 138,114.70 µm 降到 107,433.05 µm，减少 22.21%。10% 组的 met5 满载格为 539/841，比 20% 组的 692 少了 153 格。10% 的 setup / hold 最差裕量分别是 +72.250 / +50.392 ps，两种 TNS 都为 0，且全片没有全局布线溢出。

10% 组仍有 65 个最大转换时间违例引脚和 17 个最大电容违例引脚。两个最差引脚与 20% 相同，因此建议从 10% 副本定位这两根网的负载和走线，复查全片电气约束后再讨论详细布线。[三组数据与原始报告](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/README.md)

## 3.12.2 · 10% 副本的两根长网局部修复

12 月 3 日，`_101881_/Y` 只带 1 个负载，`_084954_/Y` 带 5 个负载；修复前走线分别占最大总负载的 98.2%、93.9%。在独立副本将两个 NOR2 驱动各升一档，并在邻近空站点完成合法放置。第一根导轨从 821.1 µm 缩到 469.2 µm，第二根保持 972.9 µm，依靠更强的驱动通过检查。全片最大转换时间违例引脚 65 → 57，最大电容违例引脚 17 → 15，两类均无新增。Setup / hold 最差裕量仍为 +72.250 / +50.392 ps，两类 TNS 均为零。正式第 15 轮容器仍暂停，本次停在增量全局布线。[修复过程、数据和数据库](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/eco-two-drivers/README.md)

## 3.12.2 · 原驱动下单独重布 _055288_

在已修两门的 10% 候选中，`_111694_/Y` 只带两个输入，原走线占最大负载的 97.6%。保留 A21OI_2，增量重布这一根网。全局线长 931.5 → 524.4 µm，最大总负载 178.749 → 88.222 fF。输出及两个接收脚的转换时间全部达标。全片转换时间违例引脚 57 → 54，电容违例引脚 15 → 14，无新增项；setup / hold 最差裕量保持 +72.250 / +50.392 ps，两类 TNS 均为 0。正式第 15 轮继续暂停。[对照数据与保存的 GRT 候选](../../physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/eco-111694/README.md)
