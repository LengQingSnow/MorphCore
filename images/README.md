# MorphCore · Figure gallery / 项目图册

[Project README / 返回项目](../README.md) · [English SVG](MorphCore_Chat_SVG_Bilingual/EN/) · [中文 SVG](MorphCore_Chat_SVG_Bilingual/ZH/) · [HD PNG](HD/)

**50 MHz OpenFrame** covers the routed core and user-area interfaces. The carrier provides the pad ring. The earlier **80 MHz** result refers to the core at TT.

**50 MHz 版**包含核心和 OpenFrame 用户区外围。焊盘环由载板提供。**80 MHz** 是早期核心的典型角结果。

## Layout views / 版图与截图

| ID | English | 中文 | Source / 来源 |
|---|---|---|---|
| 01 | [Core floorplan](01-floorplan.png) | [核心平面布局](01-floorplan.png) | OpenROAD · ODB |
| 01A | [Module placement](01a-floorplan-modules.png) | [模块分布](01a-floorplan-modules-zh.png) | DEF + LEF + gate netlist |
| 02 | [Core power grid](02-power-grid.png) | [核心供电网格](02-power-grid.png) | OpenROAD · ODB |
| 03 | [SRAM pin routes](03-sram-pin-routing.png) | [SRAM 引脚布线](03-sram-pin-routing.png) | OpenROAD · ODB |
| 04 | [Logic cell routing](04-standard-cell-routing.png) | [标准单元走线](04-standard-cell-routing.png) | OpenROAD · ODB |
| 05 | [TT setup](05-openroad-gui.png) | [典型角 Setup](05-openroad-gui.png) | OpenROAD · TT |
| 05A | [Clock tree](05a-clock-tree.png) | [核心时钟树](05a-clock-tree.png) | OpenROAD · Clock Tree Viewer |
| 05C | [Clock routes](05c-clock-routing-layout.png) | [时钟走线](05c-clock-routing-layout.png) | OpenROAD · ODB |
| 05D | [SS setup](05d-ss-timing-gui.png) | [慢角 Setup](05d-ss-timing-gui.png) | OpenROAD · SS |
| 05E | [FF hold](05e-ff-hold-gui.png) | [快角 Hold](05e-ff-hold-gui.png) | OpenROAD · FF |
| 06 | [Placement density](06-placement-density.png) | [布局密度](06-placement-density.png) | OpenROAD · ODB |
| 07 | [Pin density](07-pin-density.png) | [引脚密度](07-pin-density.png) | OpenROAD · ODB |
| 08 | [Earlier E1 congestion](08-e1-routing-congestion.png) | [早期 E1 拥塞估计](08-e1-routing-congestion.png) | E1 · Global routing |
| 08A | [Merged user area](08a-openframe-gds.png) | [合并后的用户区](08a-openframe-gds.png) | KLayout · GDS |
| 08B | [Wrapper routes](08b-frame-signals.png) | [外围信号走线](08b-frame-signals.png) | DEF · centerlines / 中心线示意 |
| 08C | [Wrapper power](08c-frame-power.png) | [外围供电网格](08c-frame-power.png) | OpenROAD · wrapper ODB |
| 08D | [Reset buffer](08d-frame-reset.png) | [复位缓冲器](08d-frame-reset.png) | KLayout · GDS |
| 08E | [SRAM clock driver](08e-sram-leaf.png) | [SRAM 时钟驱动](08e-sram-leaf.png) | KLayout · GDS |

In 08B, blue marks inputs, green outputs, orange clock and reset, and gray loopbacks. Line widths are enlarged for visibility. View 08C shows the core as a macro. Open 08A to see inside.

图 08B 按实际坐标画出走线中心线，线宽放大。蓝色为输入，绿色为输出，橙色为时钟和复位，灰色为回环。图 08C 只展开外围，核心内部见图 08A。

## Architecture and core / 架构与核心

| ID | English · SVG | 中文 · SVG | HD PNG |
|---|---|---|---|
| 09 | [Project roadmap](MorphCore_Chat_SVG_Bilingual/EN/09-stage-roadmap.svg) | [项目阶段路线](MorphCore_Chat_SVG_Bilingual/ZH/09-stage-roadmap.svg) | [EN](HD/EN/09-stage-roadmap.png) · [中文](HD/ZH/09-stage-roadmap.png) |
| 10 | [SoC architecture](MorphCore_Chat_SVG_Bilingual/EN/10-soc-architecture.svg) | [SoC 整机架构](MorphCore_Chat_SVG_Bilingual/ZH/10-soc-architecture.svg) | [EN](HD/EN/10-soc-architecture.png) · [中文](HD/ZH/10-soc-architecture.png) |
| 11 | [System bus and MMIO map](MorphCore_Chat_SVG_Bilingual/EN/11-bus-and-mmio.svg) | [系统总线与 MMIO 地址](MorphCore_Chat_SVG_Bilingual/ZH/11-bus-and-mmio.svg) | [EN](HD/EN/11-bus-and-mmio.png) · [中文](HD/ZH/11-bus-and-mmio.png) |
| 12 | [4-bit compute brick](MorphCore_Chat_SVG_Bilingual/EN/12-compute-brick.svg) | [4 位乘法小块](MorphCore_Chat_SVG_Bilingual/ZH/12-compute-brick.svg) | [EN](HD/EN/12-compute-brick.png) · [中文](HD/ZH/12-compute-brick.png) |
| 13A | [Processing element datapath](MorphCore_Chat_SVG_Bilingual/EN/13a-pe-datapath.svg) | [PE 数据通路](MorphCore_Chat_SVG_Bilingual/ZH/13a-pe-datapath.svg) | [EN](HD/EN/13a-pe-datapath.png) · [中文](HD/ZH/13a-pe-datapath.png) |
| 13B | [INT4, INT8 and INT16 modes](MorphCore_Chat_SVG_Bilingual/EN/13b-pe-precision-modes.svg) | [INT4、INT8 与 INT16 精度模式](MorphCore_Chat_SVG_Bilingual/ZH/13b-pe-precision-modes.svg) | [EN](HD/EN/13b-pe-precision-modes.png) · [中文](HD/ZH/13b-pe-precision-modes.png) |
| 14 | [4×4 MAC array and tiling](MorphCore_Chat_SVG_Bilingual/EN/14-mac-array-and-tiles.svg) | [4×4 MAC 阵列与分块](MorphCore_Chat_SVG_Bilingual/ZH/14-mac-array-and-tiles.svg) | [EN](HD/EN/14-mac-array-and-tiles.png) · [中文](HD/ZH/14-mac-array-and-tiles.png) |
| 15 | [SRAM banks and read timing](MorphCore_Chat_SVG_Bilingual/EN/15-sram-banks-and-read-timing.svg) | [SRAM 分组与读时序](MorphCore_Chat_SVG_Bilingual/ZH/15-sram-banks-and-read-timing.svg) | [EN](HD/EN/15-sram-banks-and-read-timing.png) · [中文](HD/ZH/15-sram-banks-and-read-timing.png) |
| 16 | [NPU internal interconnect](MorphCore_Chat_SVG_Bilingual/EN/16-npu-internal-connections.svg) | [NPU 内部连接](MorphCore_Chat_SVG_Bilingual/ZH/16-npu-internal-connections.svg) | [EN](HD/EN/16-npu-internal-connections.png) · [中文](HD/ZH/16-npu-internal-connections.png) |
| 17A | [CNN, GEMM and post-processing](MorphCore_Chat_SVG_Bilingual/EN/17a-cnn-gemm-and-postprocessing.svg) | [CNN、GEMM 与后处理](MorphCore_Chat_SVG_Bilingual/ZH/17a-cnn-gemm-and-postprocessing.svg) | [EN](HD/EN/17a-cnn-gemm-and-postprocessing.png) · [中文](HD/ZH/17a-cnn-gemm-and-postprocessing.png) |
| 17B | [Integer quantization example](MorphCore_Chat_SVG_Bilingual/EN/17b-quantization-example.svg) | [整数量化示例](MorphCore_Chat_SVG_Bilingual/ZH/17b-quantization-example.svg) | [EN](HD/EN/17b-quantization-example.png) · [中文](HD/ZH/17b-quantization-example.png) |
| 18 | [DMA, peripherals and interrupts](MorphCore_Chat_SVG_Bilingual/EN/18-dma-peripherals-and-irq.svg) | [DMA、外设与中断](MorphCore_Chat_SVG_Bilingual/ZH/18-dma-peripherals-and-irq.svg) | [EN](HD/EN/18-dma-peripherals-and-irq.png) · [中文](HD/ZH/18-dma-peripherals-and-irq.png) |
| 19 | [Boot-to-GEMM execution sequence](MorphCore_Chat_SVG_Bilingual/EN/19-boot-to-gemm-sequence.svg) | [从启动到 GEMM 的执行顺序](MorphCore_Chat_SVG_Bilingual/ZH/19-boot-to-gemm-sequence.svg) | [EN](HD/EN/19-boot-to-gemm-sequence.png) · [中文](HD/ZH/19-boot-to-gemm-sequence.png) |
| 20 | [MNIST inference and reference comparison](MorphCore_Chat_SVG_Bilingual/EN/20-mnist-inference.svg) | [MNIST 推理与黄金模型对照](MorphCore_Chat_SVG_Bilingual/ZH/20-mnist-inference.svg) | [EN](HD/EN/20-mnist-inference.png) · [中文](HD/ZH/20-mnist-inference.png) |
| 21 | [Verification and agent workflow](MorphCore_Chat_SVG_Bilingual/EN/21-verification-and-agent-workflow.svg) | [验证与 Agent 工作流](MorphCore_Chat_SVG_Bilingual/ZH/21-verification-and-agent-workflow.svg) | [EN](HD/EN/21-verification-and-agent-workflow.png) · [中文](HD/ZH/21-verification-and-agent-workflow.png) |
| 22A | [Single-PE area comparison](MorphCore_Chat_SVG_Bilingual/EN/22a-single-pe-area.svg) | [单 PE 面积对照](MorphCore_Chat_SVG_Bilingual/ZH/22a-single-pe-area.svg) | [EN](HD/EN/22a-single-pe-area.png) · [中文](HD/ZH/22a-single-pe-area.png) |
| 22B | [Single-PE WNS comparison](MorphCore_Chat_SVG_Bilingual/EN/22b-single-pe-wns.svg) | [单 PE WNS 对照](MorphCore_Chat_SVG_Bilingual/ZH/22b-single-pe-wns.svg) | [EN](HD/EN/22b-single-pe-wns.png) · [中文](HD/ZH/22b-single-pe-wns.png) |
| 22C | [SoC PPA comparison](MorphCore_Chat_SVG_Bilingual/EN/22c-soc-ppa-comparison.svg) | [整机 PPA 对照](MorphCore_Chat_SVG_Bilingual/ZH/22c-soc-ppa-comparison.svg) | [EN](HD/EN/22c-soc-ppa-comparison.png) · [中文](HD/ZH/22c-soc-ppa-comparison.png) |
| 23 | [OpenROAD RTL-to-GDS flow](MorphCore_Chat_SVG_Bilingual/EN/23-openroad-rtl-to-gds.svg) | [OpenROAD 的 RTL 到 GDS 流程](MorphCore_Chat_SVG_Bilingual/ZH/23-openroad-rtl-to-gds.svg) | [EN](HD/EN/23-openroad-rtl-to-gds.png) · [中文](HD/ZH/23-openroad-rtl-to-gds.png) |
| 24 | [Physical closure checkpoints](MorphCore_Chat_SVG_Bilingual/EN/24-physical-closure-checkpoints.svg) | [后端收敛的检查点](MorphCore_Chat_SVG_Bilingual/ZH/24-physical-closure-checkpoints.svg) | [EN](HD/EN/24-physical-closure-checkpoints.png) · [中文](HD/ZH/24-physical-closure-checkpoints.png) |
| 25 | [What the 50 MHz checks cover](MorphCore_Chat_SVG_Bilingual/EN/25-final-acceptance.svg) | [50 MHz 版本的验证结果](MorphCore_Chat_SVG_Bilingual/ZH/25-final-acceptance.svg) | [EN](HD/EN/25-final-acceptance.png) · [中文](HD/ZH/25-final-acceptance.png) |
| 25A | [80 MHz core at TT](MorphCore_Chat_SVG_Bilingual/EN/25a-core-80mhz.svg) | [80 MHz 核心验收（TT）](MorphCore_Chat_SVG_Bilingual/ZH/25a-core-80mhz.svg) | [EN](HD/EN/25a-core-80mhz.png) · [中文](HD/ZH/25a-core-80mhz.png) |
| 26 | [NPU START and busy state](MorphCore_Chat_SVG_Bilingual/EN/26-npu-start-state.svg) | [NPU START 与忙状态](MorphCore_Chat_SVG_Bilingual/ZH/26-npu-start-state.svg) | [EN](HD/EN/26-npu-start-state.png) · [中文](HD/ZH/26-npu-start-state.png) |
| 27A | [PE INT16 waveform](MorphCore_Chat_SVG_Bilingual/EN/27a-pe-int16-waveform.svg) | [PE INT16 波形](MorphCore_Chat_SVG_Bilingual/ZH/27a-pe-int16-waveform.svg) | [EN](HD/EN/27a-pe-int16-waveform.png) · [中文](HD/ZH/27a-pe-int16-waveform.png) |
| 27B | [SRAM read waveform](MorphCore_Chat_SVG_Bilingual/EN/27b-sram-read-waveform.svg) | [SRAM 读波形](MorphCore_Chat_SVG_Bilingual/ZH/27b-sram-read-waveform.svg) | [EN](HD/EN/27b-sram-read-waveform.png) · [中文](HD/ZH/27b-sram-read-waveform.png) |
| 28 | [Ibex firmware boot design](MorphCore_Chat_SVG_Bilingual/EN/28-ibex-firmware-boot-design.svg) | [Ibex 固件启动设计](MorphCore_Chat_SVG_Bilingual/ZH/28-ibex-firmware-boot-design.svg) | [EN](HD/EN/28-ibex-firmware-boot-design.png) · [中文](HD/ZH/28-ibex-firmware-boot-design.png) |

## Integration and routing / 集成与布线

| ID | English · SVG | 中文 · SVG | HD PNG |
|---|---|---|---|
| 29 | [Where the core sits in OpenFrame](MorphCore_Chat_SVG_Bilingual/EN/29-openframe-placement.svg) | [核心在 OpenFrame 用户区里的位置](MorphCore_Chat_SVG_Bilingual/ZH/29-openframe-placement.svg) | [EN](HD/EN/29-openframe-placement.png) · [中文](HD/ZH/29-openframe-placement.png) |
| 30 | [How the 44 GPIOs are assigned](MorphCore_Chat_SVG_Bilingual/EN/30-gpio-map.svg) | [44 个 GPIO 怎样分配](MorphCore_Chat_SVG_Bilingual/ZH/30-gpio-map.svg) | [EN](HD/EN/30-gpio-map.png) · [中文](HD/ZH/30-gpio-map.png) |
| 31 | [Where power enters the core](MorphCore_Chat_SVG_Bilingual/EN/31-power-and-connectivity.svg) | [电源在哪里接入核心？](MorphCore_Chat_SVG_Bilingual/ZH/31-power-and-connectivity.svg) | [EN](HD/EN/31-power-and-connectivity.png) · [中文](HD/ZH/31-power-and-connectivity.png) |
| 32A | [Two fixes at the core boundary](MorphCore_Chat_SVG_Bilingual/EN/32a-boundary-repairs.svg) | [两处小改动怎样解决接口问题](MorphCore_Chat_SVG_Bilingual/ZH/32a-boundary-repairs.svg) | [EN](HD/EN/32a-boundary-repairs.png) · [中文](HD/ZH/32a-boundary-repairs.png) |
| 32B | [Resistance and capacitance of 21 interface routes](MorphCore_Chat_SVG_Bilingual/EN/32b-interface-rc.svg) | [21 段顶层接口走线的电阻和电容](MorphCore_Chat_SVG_Bilingual/ZH/32b-interface-rc.svg) | [EN](HD/EN/32b-interface-rc.png) · [中文](HD/ZH/32b-interface-rc.png) |
| 33A | [Driving the clock and reset of one SRAM](MorphCore_Chat_SVG_Bilingual/EN/33a-sram-driver.svg) | [一颗 SRAM 的时钟和复位怎样驱动](MorphCore_Chat_SVG_Bilingual/ZH/33a-sram-driver.svg) | [EN](HD/EN/33a-sram-driver.png) · [中文](HD/ZH/33a-sram-driver.png) |
| 33B | [Checking the transition at each SRAM pin](MorphCore_Chat_SVG_Bilingual/EN/33b-sram-receiver-slew.svg) | [逐颗检查 SRAM 引脚的转换时间](MorphCore_Chat_SVG_Bilingual/ZH/33b-sram-receiver-slew.svg) | [EN](HD/EN/33b-sram-receiver-slew.png) · [中文](HD/ZH/33b-sram-receiver-slew.png) |
| 33C | [The 46 SRAM22 marker edits](MorphCore_Chat_SVG_Bilingual/EN/33c-sram-marker-audit.svg) | [SRAM22 的 46 处标记修订](MorphCore_Chat_SVG_Bilingual/ZH/33c-sram-marker-audit.svg) | [EN](HD/EN/33c-sram-marker-audit.png) · [中文](HD/ZH/33c-sram-marker-audit.png) |
| 34A | [From the typical core to three-corner timing](MorphCore_Chat_SVG_Bilingual/EN/34a-implementation-history.svg) | [从典型角核心到用户区三种工艺角](MorphCore_Chat_SVG_Bilingual/ZH/34a-implementation-history.svg) | [EN](HD/EN/34a-implementation-history.png) · [中文](HD/ZH/34a-implementation-history.png) |
| 34B | [The last seven detailed routing iterations](MorphCore_Chat_SVG_Bilingual/EN/34b-routing-closeout.svg) | [最后七轮详细布线怎样收敛](MorphCore_Chat_SVG_Bilingual/ZH/34b-routing-closeout.svg) | [EN](HD/EN/34b-routing-closeout.png) · [中文](HD/ZH/34b-routing-closeout.png) |
| 34C | [What changed after the local repair?](MorphCore_Chat_SVG_Bilingual/EN/34c-route-continuity.svg) | [局部修复后，哪些东西真的变了？](MorphCore_Chat_SVG_Bilingual/ZH/34c-route-continuity.svg) | [EN](HD/EN/34c-route-continuity.png) · [中文](HD/ZH/34c-route-continuity.png) |
| 35A | [Where the five metal layers carry signal routes](MorphCore_Chat_SVG_Bilingual/EN/35a-metal-trace-density.svg) | [五层金属分别把线走在哪里？](MorphCore_Chat_SVG_Bilingual/ZH/35a-metal-trace-density.svg) | [EN](HD/EN/35a-metal-trace-density.png) · [中文](HD/ZH/35a-metal-trace-density.png) |
| 35B | [How much routing stays on the lower layers?](MorphCore_Chat_SVG_Bilingual/EN/35b-metal-length-vias.svg) | [底层金属承担了多少走线？](MorphCore_Chat_SVG_Bilingual/ZH/35b-metal-length-vias.svg) | [EN](HD/EN/35b-metal-length-vias.png) · [中文](HD/ZH/35b-metal-length-vias.png) |

## Timing and verification / 时序与验证

| ID | English · SVG | 中文 · SVG | HD PNG |
|---|---|---|---|
| 36A | [Where does the 20 ns timing check start?](MorphCore_Chat_SVG_Bilingual/EN/36a-timing-model.svg) | [20 ns 的时序检查从哪里算起？](MorphCore_Chat_SVG_Bilingual/ZH/36a-timing-model.svg) | [EN](HD/EN/36a-timing-model.png) · [中文](HD/ZH/36a-timing-model.png) |
| 36B | [Three corners, two library-loading checks](MorphCore_Chat_SVG_Bilingual/EN/36b-corner-slack.svg) | [三个工艺角，两种加载方式](MorphCore_Chat_SVG_Bilingual/ZH/36b-corner-slack.svg) | [EN](HD/EN/36b-corner-slack.png) · [中文](HD/ZH/36b-corner-slack.png) |
| 36C | [How the slow setup path leaves 127.349 ps](MorphCore_Chat_SVG_Bilingual/EN/36c-slow-setup.svg) | [慢角 Setup 怎样算出 127.349 ps？](MorphCore_Chat_SVG_Bilingual/ZH/36c-slow-setup.svg) | [EN](HD/EN/36c-slow-setup.png) · [中文](HD/ZH/36c-slow-setup.png) |
| 36D | [How the fast hold path leaves 109.544 ps](MorphCore_Chat_SVG_Bilingual/EN/36d-fast-hold.svg) | [快角 Hold 怎样算出 109.544 ps？](MorphCore_Chat_SVG_Bilingual/ZH/36d-fast-hold.svg) | [EN](HD/EN/36d-fast-hold.png) · [中文](HD/ZH/36d-fast-hold.png) |
| 36E | [Cell delays along the critical paths](MorphCore_Chat_SVG_Bilingual/EN/36e-critical-cells.svg) | [关键路径中，每级逻辑花了多久？](MorphCore_Chat_SVG_Bilingual/ZH/36e-critical-cells.svg) | [EN](HD/EN/36e-critical-cells.png) · [中文](HD/ZH/36e-critical-cells.png) |
| 37 | [From reset to the first UART packet](MorphCore_Chat_SVG_Bilingual/EN/37-frame-boot.svg) | [从上电复位到第一包串口数据](MorphCore_Chat_SVG_Bilingual/ZH/37-frame-boot.svg) | [EN](HD/EN/37-frame-boot.png) · [中文](HD/ZH/37-frame-boot.png) |
| 38 | [Checking the user layout against the netlist](MorphCore_Chat_SVG_Bilingual/EN/38-independent-lvs.svg) | [怎样核对用户区版图和网表？](MorphCore_Chat_SVG_Bilingual/ZH/38-independent-lvs.svg) | [EN](HD/EN/38-independent-lvs.png) · [中文](HD/ZH/38-independent-lvs.png) |
| 39 | [Default precheck and separate checks](MorphCore_Chat_SVG_Bilingual/EN/39-precheck-status.svg) | [默认预检和补充检查各走到哪一步？](MorphCore_Chat_SVG_Bilingual/ZH/39-precheck-status.svg) | [EN](HD/EN/39-precheck-status.png) · [中文](HD/ZH/39-precheck-status.png) |
| 40 | [Rebuilding the user area from the routed core](MorphCore_Chat_SVG_Bilingual/EN/40-handoff-replay.svg) | [从已布线核心重建用户区](MorphCore_Chat_SVG_Bilingual/ZH/40-handoff-replay.svg) | [EN](HD/EN/40-handoff-replay.png) · [中文](HD/ZH/40-handoff-replay.png) |

[Local report references / 图表数据出处](MorphCore_Chat_SVG_Bilingual/README.txt)
