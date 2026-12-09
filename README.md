# MorphCore SoC

English first · [中文说明](#中文)

An RV32IMC SoC with a reconfigurable INT4/INT8/INT16 processing element, a 4×4 matrix accelerator, and an end-to-end SKY130HD physical implementation.

![MorphCore SoC system architecture](images/MorphCore_Chat_SVG_Bilingual/EN/10-soc-architecture.svg)

## What is implemented

| Component | Implementation |
| --- | --- |
| Processor and interconnect | lowRISC Ibex runs bare-metal firmware. A shared bus connects instruction fetch, CPU data accesses, and DMA to ROM, SRAM, and memory-mapped devices. |
| Accelerator | Four 4-bit compute bricks per PE, a 4×4 MAC array, K tiling, GEMM, convolution, pooling, and quantized writeback. The integrated main matrix path uses INT8. The separate precision-dot interface handles INT4 and INT16 inference. |
| On-chip memory | Thirteen 1 KiB SRAM22 hard macros. System RAM, activation RAM, and weight RAM use four banks each. The NPU has one local scratchpad for buffering and results. |
| Interfaces and demo | UART, GPIO, timer, interrupt controller, and DMA. MorphCore Studio sends a quantized handwritten-digit frame and compares the CPU-returned results with a Python integer reference. |

## Verification and physical results

The UART boot test completes a 2×3 by 3×5 GEMM, returns ten results, and records 30 effective MACs. The frozen CPU configuration passed 48 ISA programs. The inference regression checked three fixed images in four precision modes, with **504 intermediate or score values and 12 classes** matching the integer reference. [System test guide](experiments/soc_system/README.md) · [ISA and inference evidence](docs/stage3/3.12-acceptance.md)

| Final SKY130HD result | Value |
| --- | ---: |
| Clock constraint | **80 MHz · 12.5 ns** |
| Setup WNS / TNS | **+1.573018 ns / 0 ns** |
| Hold WNS / TNS | **+0.114935 ns / 0 ns** |
| Router DRC / independent whole-chip DRC | **0 / 0** |
| Antenna nets / max slew / max capacitance violations | **0 / 0 / 0** |
| Hierarchical LVS opens / shorts | **0 / 0** |
| Routed CEC and supply connectivity | **Pass** |

These are post-layout results using extracted SPEF. The final archive contains the last DRC-clean routing checkpoint, the final ODB and GDS, the timing constraints, and the acceptance records.

[15 acceptance gates](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/acceptance-gates.json) · [Last DRC-clean ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/routed-drc0.odb.gz) · [Final ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.odb.gz) · [Final GDS](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.gds.gz) · [SHA-256 manifest](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/uncompressed.sha256)

## What each agent did

| Agent | Role in MorphCore | Example |
| --- | --- | --- |
| **SiliconCrew** | Module implementation and self-checking functional verification | Organized Icarus Verilog runs for arithmetic and NPU interfaces. SRAM readback was compared with Python reference results, including a repeated START while busy. [Command tests](experiments/sram22_array_int8/README_command.md) |
| **RTLScout** | RTL optimization of the processing element | Generated and scored PE candidates. Eval 6 reduced stand-alone PE standard-cell area by about **50.9%** at the 10 ns comparison target. The separate whole-SoC A/B reduced mapped cell area by **1.15%** and increased estimated energy per frame by **5.61%**, at equal cycle count for that workload. [PE measurements](experiments/rtl_agent/sky130_pe_finish_20261129_123031/comparison.csv) · [SoC A/B](experiments/soc_ab/README.md) |
| **ORFS-Agent** | Physical-design parameter seeding and metric comparison | Supplied initial density, padding and CTS-related settings. Its deterministic routines compared CTS and finish reports. OpenROAD and independent checks produced the final evidence. [Parameter seed](physical/soc_sky130hd/agent-seed.mk) · [Physical design record](physical/soc_sky130hd/README.md) |

Our RTLScout integration uses **OpenCode** as its model runner. SiliconCrew uses a separate Codex SDK connection. [Agent setup](agents/README.md) · [OpenCode integration script](agents/rtlscout-plus.sh)

## Repository and demo

| Path | What it contains |
| --- | --- |
| [`rtl/`](rtl/) and [`spec/`](spec/) | Compute units, SoC interconnect and IP integration, and the generated address-map inputs |
| [`firmware/`](firmware/) | Boot ROM sources, drivers, and inference application |
| [`verification/`](verification/) and [`experiments/`](experiments/) | Testbenches, build scripts, and recorded results |
| [`physical/soc_sky130hd/`](physical/soc_sky130hd/) | ORFS configuration, constraints, Tcl/Python checks, and final layout evidence |
| [`models/mnist/`](models/mnist/) and [`studio/`](studio/) | Network weights, integer reference, UART sample frames, and browser demo |
| [`images/`](images/) | Bilingual architecture drawings and OpenROAD captures |

Open the Studio from [`studio/Start-Studio.cmd`](studio/Start-Studio.cmd) on the configured Windows/WSL setup. Choose a saved demo to replay existing results, or use the prepared simulation environment to submit a new image. [Studio instructions](studio/README.md) · [Pinned environment](environment.lock) · [Stage records](docs/stage3/PROGRESS.md)

## Engineering figures

All 25 English diagrams are available below. The [Chinese edition](#中文) contains the matching 25 SVGs.

<details>
<summary>System and compute architecture · 09–16</summary>

**Project roadmap**

![Project roadmap](images/MorphCore_Chat_SVG_Bilingual/EN/09-stage-roadmap.svg)

**SoC architecture**

![SoC architecture](images/MorphCore_Chat_SVG_Bilingual/EN/10-soc-architecture.svg)

**System bus and MMIO map**

![System bus and MMIO map](images/MorphCore_Chat_SVG_Bilingual/EN/11-bus-and-mmio.svg)

**4-bit compute brick**

![4-bit compute brick](images/MorphCore_Chat_SVG_Bilingual/EN/12-compute-brick.svg)

**Processing element datapath**

![Processing element datapath](images/MorphCore_Chat_SVG_Bilingual/EN/13a-pe-datapath.svg)

**INT4, INT8 and INT16 modes**

![INT4, INT8 and INT16 modes](images/MorphCore_Chat_SVG_Bilingual/EN/13b-pe-precision-modes.svg)

**4×4 MAC array and tiling**

![4×4 MAC array and tiling](images/MorphCore_Chat_SVG_Bilingual/EN/14-mac-array-and-tiles.svg)

**SRAM banks and read timing**

![SRAM banks and read timing](images/MorphCore_Chat_SVG_Bilingual/EN/15-sram-banks-and-read-timing.svg)

**NPU internal interconnect**

![NPU internal interconnect](images/MorphCore_Chat_SVG_Bilingual/EN/16-npu-internal-connections.svg)

</details>

<details>
<summary>Data flow, inference and verification · 17–21</summary>

**CNN, GEMM and post-processing**

![CNN, GEMM and post-processing](images/MorphCore_Chat_SVG_Bilingual/EN/17a-cnn-gemm-and-postprocessing.svg)

**Integer quantization example**

![Integer quantization example](images/MorphCore_Chat_SVG_Bilingual/EN/17b-quantization-example.svg)

**DMA, peripherals and interrupts**

![DMA, peripherals and interrupts](images/MorphCore_Chat_SVG_Bilingual/EN/18-dma-peripherals-and-irq.svg)

**Boot-to-GEMM execution sequence**

![Boot-to-GEMM execution sequence](images/MorphCore_Chat_SVG_Bilingual/EN/19-boot-to-gemm-sequence.svg)

**MNIST inference and reference comparison**

![MNIST inference and reference comparison](images/MorphCore_Chat_SVG_Bilingual/EN/20-mnist-inference.svg)

**Verification and agent workflow**

![Verification and agent workflow](images/MorphCore_Chat_SVG_Bilingual/EN/21-verification-and-agent-workflow.svg)

</details>

<details>
<summary>PPA, physical design and waveforms · 22–28</summary>

**Single-PE area comparison**

![Single-PE area comparison](images/MorphCore_Chat_SVG_Bilingual/EN/22a-single-pe-area.svg)

**Single-PE WNS comparison**

![Single-PE WNS comparison](images/MorphCore_Chat_SVG_Bilingual/EN/22b-single-pe-wns.svg)

**SoC PPA comparison**

![SoC PPA comparison](images/MorphCore_Chat_SVG_Bilingual/EN/22c-soc-ppa-comparison.svg)

**OpenROAD RTL-to-GDS flow**

![OpenROAD RTL-to-GDS flow](images/MorphCore_Chat_SVG_Bilingual/EN/23-openroad-rtl-to-gds.svg)

**Physical closure checkpoints**

![Physical closure checkpoints](images/MorphCore_Chat_SVG_Bilingual/EN/24-physical-closure-checkpoints.svg)

**Final acceptance checks**

![Final acceptance checks](images/MorphCore_Chat_SVG_Bilingual/EN/25-final-acceptance.svg)

**NPU START and busy state**

![NPU START and busy state](images/MorphCore_Chat_SVG_Bilingual/EN/26-npu-start-state.svg)

**PE INT16 waveform**

![PE INT16 waveform](images/MorphCore_Chat_SVG_Bilingual/EN/27a-pe-int16-waveform.svg)

**SRAM read waveform**

![SRAM read waveform](images/MorphCore_Chat_SVG_Bilingual/EN/27b-sram-read-waveform.svg)

**Ibex firmware boot design**

![Ibex firmware boot design](images/MorphCore_Chat_SVG_Bilingual/EN/28-ibex-firmware-boot-design.svg)

</details>

## OpenROAD layout and heat maps

The floorplan, power grid, wire close-ups, GUI, placement density, and pin density come from the final 80 MHz layout. The routing congestion view comes from the E1 global-routing checkpoint.

<details>
<summary>Layout and routing close-ups · 01–05 / 版图和走线细节</summary>

**Floorplan / 平面布局**

![Floorplan / 平面布局](images/01-floorplan.png)

**Power grid / 电源网络**

![Power grid / 电源网络](images/02-power-grid.png)

**SRAM pin routing / SRAM 引脚走线**

![SRAM pin routing / SRAM 引脚走线](images/03-sram-pin-routing.png)

**Standard-cell routing / 标准单元走线**

![Standard-cell routing / 标准单元走线](images/04-standard-cell-routing.png)

**OpenROAD GUI / OpenROAD 全屏视图**

![OpenROAD GUI / OpenROAD 全屏视图](images/05-openroad-gui.png)

</details>

<details>
<summary>Density and congestion heat maps · 06–08 / 密度与拥塞热图</summary>

**Placement density / 布局密度**

![Placement density / 布局密度](images/06-placement-density.png)

**Pin density / 引脚密度**

![Pin density / 引脚密度](images/07-pin-density.png)

**E1 global-routing congestion / E1 全局布线拥塞**

![E1 global-routing congestion / E1 全局布线拥塞](images/08-e1-routing-congestion.png)

</details>

## 中文

MorphCore 是一颗基于 **Ibex RV32IMC** 的 SoC，集成 INT4、INT8、INT16 可重构 PE 和 **4×4 矩阵乘加阵列**，使用 SKY130HD 完成从 RTL 到 GDS 的物理实现。

![MorphCore SoC 整机连接总图](images/MorphCore_Chat_SVG_Bilingual/ZH/10-soc-architecture.svg)

### 系统包含什么

| 模块 | 项目实现 |
| --- | --- |
| CPU 与互连 | Ibex 运行裸机固件，CPU 取指、数据口与 DMA 通过共享总线访问 ROM、SRAM 和外设。 |
| 加速器 | 每个 PE 由四个 4 位乘法小块组成，支持分块矩阵乘加、卷积、池化、量化和写回。整机主阵列走 INT8，独立点积接口承担 INT4、INT16 推理。 |
| 片上存储 | 共 13 颗 1 KiB SRAM22 硬宏。系统 RAM、激活、权重各 4 颗，另有 1 颗用于 NPU 暂存。 |
| 外设与演示 | UART、GPIO、Timer、中断控制器和 DMA。Studio 将手写数字打包送给固件，再把返回结果与 Python 整数模型对比。 |

### 验证与物理结果

启动用例执行 2×3 乘 3×5 的 GEMM，返回 10 项结果并核对 30 次有效 MAC。冻结的 CPU 配置通过 48 个指令测试。整机推理用三张固定图片跑四种精度，**504 个中间值或分数、12 个类别**均与整数黄金模型吻合。 [整机测试说明](experiments/soc_system/README.md) · [指令和推理证据](docs/stage3/3.12-acceptance.md)

| 最终 SKY130HD 结果 | 读数 |
| --- | ---: |
| 时钟约束 | **80 MHz · 12.5 ns** |
| Setup WNS / TNS | **+1.573018 ns / 0 ns** |
| Hold WNS / TNS | **+0.114935 ns / 0 ns** |
| 路由器 DRC / 独立全片 DRC | **0 / 0** |
| 天线网 / 最大转换时间 / 最大电容违例 | **0 / 0 / 0** |
| 层级 LVS 开路 / 短路 | **0 / 0** |
| 逻辑等价 CEC、VDD/VSS 连通 | **通过** |

时序使用最终走线提取的 SPEF。归档包含最后一轮 DRC 清零的路由检查点、交付 ODB、GDS、SDC 和验收记录。

[15 项验收](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/acceptance-gates.json) · [清零轮 ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/routed-drc0.odb.gz) · [最终 ODB](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.odb.gz) · [最终 GDS](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/6_final.gds.gz) · [SHA-256 校验表](physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209/uncompressed.sha256)

### 三个 Agent 的分工

| Agent | 在 MorphCore 中负责什么 | 实验记录 |
| --- | --- | --- |
| **SiliconCrew** | 协助实现模块，组织 Icarus Verilog 自检仿真 | 测试算术和 NPU 接口。将 SRAM 读回与 Python 黄金结果逐项对照，其中包括忙时重复写 START。 [命令测试](experiments/sram22_array_int8/README_command.md) |
| **RTLScout** | 修改和筛选单 PE 的 RTL 候选 | eval6 在 10 ns 单 PE 对照中把标准单元面积减少约 **50.9%**。同一帧整机 A/B 的周期数相同，映射面积少 **1.15%**，估算每帧能量增加 **5.61%**。 [单 PE 对照](experiments/rtl_agent/sky130_pe_finish_20261129_123031/comparison.csv) · [整机 A/B](experiments/soc_ab/README.md) |
| **ORFS-Agent** | 生成后端起始参数并比较 CTS、finish 指标 | 实际用确定性逻辑选择密度、间距、时钟树相关参数并排序候选。最终指标由 OpenROAD 和独立验证流程取得。 [起始参数](physical/soc_sky130hd/agent-seed.mk) · [后端记录](physical/soc_sky130hd/README.md) |

联调上，RTLScout 通过 **OpenCode** 运行模型，SiliconCrew 则接入 Codex SDK。 [Agent 使用记录](agents/README.md)

### 如何浏览项目

从 [规格](SPEC.md) 和 [图册](images/README.md) 了解系统，再到 [RTL](rtl/)、[固件](firmware/)、[实验与验证](experiments/)、[物理工程](physical/soc_sky130hd/) 回查。想体验演示，可以在配置好的 Windows/WSL 环境下启动 [MorphCore Studio](studio/README.md)，查看已保存的推理，或者提交一张自己的数字。 [阶段进展](docs/stage3/PROGRESS.md) · [环境版本](environment.lock)

### 中文工程图

<details>
<summary>系统和计算架构 · 09–16</summary>

**项目阶段路线**

![项目阶段路线](images/MorphCore_Chat_SVG_Bilingual/ZH/09-stage-roadmap.svg)

**SoC 整机架构**

![SoC 整机架构](images/MorphCore_Chat_SVG_Bilingual/ZH/10-soc-architecture.svg)

**系统总线与 MMIO 地址**

![系统总线与 MMIO 地址](images/MorphCore_Chat_SVG_Bilingual/ZH/11-bus-and-mmio.svg)

**4 位乘法小块**

![4 位乘法小块](images/MorphCore_Chat_SVG_Bilingual/ZH/12-compute-brick.svg)

**PE 数据通路**

![PE 数据通路](images/MorphCore_Chat_SVG_Bilingual/ZH/13a-pe-datapath.svg)

**INT4、INT8 与 INT16 精度模式**

![INT4、INT8 与 INT16 精度模式](images/MorphCore_Chat_SVG_Bilingual/ZH/13b-pe-precision-modes.svg)

**4×4 MAC 阵列与分块**

![4×4 MAC 阵列与分块](images/MorphCore_Chat_SVG_Bilingual/ZH/14-mac-array-and-tiles.svg)

**SRAM 分组与读时序**

![SRAM 分组与读时序](images/MorphCore_Chat_SVG_Bilingual/ZH/15-sram-banks-and-read-timing.svg)

**NPU 内部连接**

![NPU 内部连接](images/MorphCore_Chat_SVG_Bilingual/ZH/16-npu-internal-connections.svg)

</details>

<details>
<summary>数据流、推理和验证 · 17–21</summary>

**CNN、GEMM 与后处理**

![CNN、GEMM 与后处理](images/MorphCore_Chat_SVG_Bilingual/ZH/17a-cnn-gemm-and-postprocessing.svg)

**整数量化示例**

![整数量化示例](images/MorphCore_Chat_SVG_Bilingual/ZH/17b-quantization-example.svg)

**DMA、外设与中断**

![DMA、外设与中断](images/MorphCore_Chat_SVG_Bilingual/ZH/18-dma-peripherals-and-irq.svg)

**从启动到 GEMM 的执行顺序**

![从启动到 GEMM 的执行顺序](images/MorphCore_Chat_SVG_Bilingual/ZH/19-boot-to-gemm-sequence.svg)

**MNIST 推理与黄金模型对照**

![MNIST 推理与黄金模型对照](images/MorphCore_Chat_SVG_Bilingual/ZH/20-mnist-inference.svg)

**验证与 Agent 工作流**

![验证与 Agent 工作流](images/MorphCore_Chat_SVG_Bilingual/ZH/21-verification-and-agent-workflow.svg)

</details>

<details>
<summary>PPA、物理设计和波形 · 22–28</summary>

**单 PE 面积对照**

![单 PE 面积对照](images/MorphCore_Chat_SVG_Bilingual/ZH/22a-single-pe-area.svg)

**单 PE WNS 对照**

![单 PE WNS 对照](images/MorphCore_Chat_SVG_Bilingual/ZH/22b-single-pe-wns.svg)

**整机 PPA 对照**

![整机 PPA 对照](images/MorphCore_Chat_SVG_Bilingual/ZH/22c-soc-ppa-comparison.svg)

**OpenROAD 的 RTL 到 GDS 流程**

![OpenROAD 的 RTL 到 GDS 流程](images/MorphCore_Chat_SVG_Bilingual/ZH/23-openroad-rtl-to-gds.svg)

**后端收敛的检查点**

![后端收敛的检查点](images/MorphCore_Chat_SVG_Bilingual/ZH/24-physical-closure-checkpoints.svg)

**最终验收项**

![最终验收项](images/MorphCore_Chat_SVG_Bilingual/ZH/25-final-acceptance.svg)

**NPU START 与忙状态**

![NPU START 与忙状态](images/MorphCore_Chat_SVG_Bilingual/ZH/26-npu-start-state.svg)

**PE INT16 波形**

![PE INT16 波形](images/MorphCore_Chat_SVG_Bilingual/ZH/27a-pe-int16-waveform.svg)

**SRAM 读波形**

![SRAM 读波形](images/MorphCore_Chat_SVG_Bilingual/ZH/27b-sram-read-waveform.svg)

**Ibex 固件启动设计**

![Ibex 固件启动设计](images/MorphCore_Chat_SVG_Bilingual/ZH/28-ibex-firmware-boot-design.svg)

</details>

八张 OpenROAD 实截图和热力图见 [版图图库](#openroad-layout-and-heat-maps)，图注见 [images 索引](images/README.md)。

## Open-source tools and references · 开源工具与资料

| Area / 类别 | Upstream tools and references / 上游项目与资料 | Use in MorphCore / 用途 |
| --- | --- | --- |
| Process and cells / 工艺与单元库 | [SkyWater SKY130 PDK and SKY130HD](https://skywater-pdk.readthedocs.io/en/main/contents.html) · [Open_PDKs](https://github.com/RTimothyEdwards/open_pdks) · [Volare](https://github.com/efabless/volare) | Technology rules, high-density standard cells, and the local process setup / 工艺规则、高密库和本地工艺环境 |
| CPU and test programs / CPU 核与测试 | [RISC-V ISA specification](https://riscv.org/specifications/ratified/) · [lowRISC Ibex](https://github.com/lowRISC/ibex) · [riscv-tests](https://github.com/riscv-software-src/riscv-tests) | Open ISA, integrated RTL core, and directed ISA tests / 指令规范、处理器核和指令回归 |
| Memory IP / SRAM 宏 | [SRAM22](https://github.com/ucb-substrate/sram22) · [SRAM22 SKY130 macros](https://github.com/ucb-substrate/sram22_sky130_macros) | Used the released `sram22_256x32m4w8` macro and its Verilog, LEF, Liberty, GDS, and circuit reference views / 使用发布的 1 KiB 硬宏及各视图 |
| RTL and firmware builds / RTL 与固件构建 | [sv2v](https://github.com/zachjs/sv2v) · [Yosys](https://github.com/YosysHQ/yosys) · [ABC](https://github.com/berkeley-abc/abc) · [RISC-V GNU Toolchain](https://github.com/riscv-collab/riscv-gnu-toolchain) · [GNU Binutils](https://www.gnu.org/software/binutils/) | SV conversion, synthesis, mapping, and bare-metal firmware packing / RTL 转换、综合映射和固件打包 |
| Simulation / 仿真 | [Icarus Verilog](https://github.com/steveicarus/iverilog) · [Verilator](https://verilator.org/) · [cocotb](https://github.com/cocotb/cocotb) · [FuseSoC](https://github.com/olofk/fusesoc) · [Edalize](https://github.com/olofk/edalize) | Module tests, Python-driven Brick reference checks, and Ibex/SoC simulation builds / 模块自检、Brick 的 Python 对照和整机仿真构建 |
| Physical implementation / 物理实现 | [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD) · [ORFS](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) · [OpenSTA](https://github.com/The-OpenROAD-Project/OpenSTA) · [OpenRCX](https://github.com/The-OpenROAD-Project/OpenROAD/tree/master/src/rcx) · [TritonRoute](https://github.com/The-OpenROAD-Project/OpenROAD/tree/master/src/drt) | Placement, CTS, routing, extracted RC, and timing / 布局、时钟树、布线、寄生与时序 |
| Independent checks / 独立验证 | [KLayout](https://www.klayout.de/) · [efabless SKY130 rules](https://github.com/efabless/sky130_klayout_pdk) · [MPW Precheck](https://github.com/efabless/mpw_precheck) · [Magic](https://github.com/RTimothyEdwards/magic) · [Netgen](https://github.com/RTimothyEdwards/netgen) · [EQY](https://github.com/YosysHQ/eqy) · [ABC CEC](https://github.com/berkeley-abc/abc) | Independent DRC and LVS, the transistor-level SRAM comparison, and logic equivalence / 独立 DRC/LVS、SRAM 单宏晶体管级对照和逻辑等价 |
| Agent frameworks / Agent 框架 | [SiliconCrew](https://github.com/naman-ranka/siliconcrew) · [RTLScout](https://github.com/huawei-csl/rtlscout) · [ORFS-Agent](https://github.com/ABKGroup/ORFS-Agent) · [OpenCode](https://opencode.ai/docs/) | Module work, PE candidate search, physical settings, and model-run integration / 模块开发、PE 搜索、物理参数与模型联调 |
| RTLScout dependency / RTLScout 依赖 | [Spire HDL](https://github.com/huawei-csl/spire-hdl) | Python-embedded hardware language installed with RTLScout. The selected MorphCore PE workflow uses Verilog/SystemVerilog. / 随 RTLScout 安装的 Python 硬件描述语言。MorphCore 采用的 PE 流程使用 Verilog/SystemVerilog。 |
| Data and reference / 数据与黄金模型 | [MNIST](https://keras.io/api/datasets/mnist/) · [Python](https://www.python.org/) · [NumPy](https://numpy.org/) | MNIST images, project-trained model, integer quantization and reference comparisons / 数据、项目训练权重、量化和整数对照 |
| Runtime plumbing / 运行环境 | [Ubuntu](https://ubuntu.com/) · [Moby / Docker Engine](https://github.com/moby/moby) · [GNU Make](https://www.gnu.org/software/make/) · [Tcl](https://www.tcl.tk/) · [Node.js](https://nodejs.org/) · [Playwright](https://playwright.dev/) · [Git](https://git-scm.com/) | Containerized and scripted builds, Studio browser integration checks, and revision tracking / 容器、流程脚本、浏览器联调与版本管理 |

Reference material / 参考资料 · [OpenROAD Flow Scripts user guide](https://openroad-flow-scripts.readthedocs.io/en/latest/) · [OpenROAD documentation](https://openroad.readthedocs.io/en/latest/) · [Ibex reference manual](https://ibex-core.readthedocs.io/en/latest/) · [SKY130 layer and design rules](https://skywater-pdk.readthedocs.io/en/main/rules.html) · [RTLScout paper](https://arxiv.org/abs/2606.06530).

For pinned revisions, see [`environment.lock`](environment.lock), the [Ibex build notes](experiments/ibex_bringup/README.md), and [SRAM view provenance](physical/soc_sky130hd/evidence/README.md). 模型会话使用 OpenAI 服务，工具、验证脚本和数据来源见上表。
