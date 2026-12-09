# MorphCore 项目图册

项目架构和流程展示采用 [MorphCore 双语 SVG 图集](MorphCore_Chat_SVG_Bilingual/)。编号 09–28 覆盖 20 个主题，共 25 对中英文图。每对图可以按需要选择语言。

[图集说明](MorphCore_Chat_SVG_Bilingual/README.txt) · [中文目录](MorphCore_Chat_SVG_Bilingual/ZH/) · [英文目录](MorphCore_Chat_SVG_Bilingual/EN/)

## 架构与运行

| 主题 | 中文 | English |
| --- | --- | --- |
| 项目阶段 | [阶段路线](MorphCore_Chat_SVG_Bilingual/ZH/09-stage-roadmap.svg) | [Project roadmap](MorphCore_Chat_SVG_Bilingual/EN/09-stage-roadmap.svg) |
| SoC | [整机连接总图](MorphCore_Chat_SVG_Bilingual/ZH/10-soc-architecture.svg) | [SoC architecture](MorphCore_Chat_SVG_Bilingual/EN/10-soc-architecture.svg) |
| NPU | [NPU 内部连接](MorphCore_Chat_SVG_Bilingual/ZH/16-npu-internal-connections.svg) | [NPU data and control paths](MorphCore_Chat_SVG_Bilingual/EN/16-npu-internal-connections.svg) |
| 硬件与固件交互 | [从启动到 GEMM 读回](MorphCore_Chat_SVG_Bilingual/ZH/19-boot-to-gemm-sequence.svg) | [Boot-to-GEMM sequence](MorphCore_Chat_SVG_Bilingual/EN/19-boot-to-gemm-sequence.svg) |
| 应用演示 | [MNIST 推理](MorphCore_Chat_SVG_Bilingual/ZH/20-mnist-inference.svg) | [MNIST inference](MorphCore_Chat_SVG_Bilingual/EN/20-mnist-inference.svg) |
| 物理实现 | [RTL 到 GDS](MorphCore_Chat_SVG_Bilingual/ZH/23-openroad-rtl-to-gds.svg) | [RTL-to-GDS flow](MorphCore_Chat_SVG_Bilingual/EN/23-openroad-rtl-to-gds.svg) |
| 最终验收 | [80 MHz 交付](MorphCore_Chat_SVG_Bilingual/ZH/25-final-acceptance.svg) | [80 MHz acceptance](MorphCore_Chat_SVG_Bilingual/EN/25-final-acceptance.svg) |

## OpenROAD 截图

| 文件 | 来源 |
| --- | --- |
| [整片布局](01-floorplan.png) · [供电网格](02-power-grid.png) | 最终 80 MHz 交付版图 |
| [按模块标色的版图](01a-floorplan-modules.png) | 原图叠加最终 DEF 的单元坐标和门级网表的归属信息，SRAM 框来自宏尺寸和实际坐标 |
| [SRAM 宏边缘走线](03-sram-pin-routing.png) · [标准单元区走线](04-standard-cell-routing.png) · [OpenROAD 窗口](05-openroad-gui.png) | 最终 80 MHz 交付版图 |
| [core_clock 时钟树](05a-clock-tree.png) | 最终 80 MHz 的 ODB、SDC 和 SPEF，在 OpenROAD Clock Tree Viewer 中导出 |
| [OpenROAD 时钟树查看器实截图](05b-clock-tree-gui.png) | 最终 80 MHz 版的 GUI 窗口。左侧显示时钟走线，右侧显示 core_clock 的树结构 |
| [全片时钟走线](05c-clock-routing-layout.png) | 最终 80 MHz 版图画布导出，和图 01 的画面尺寸、视窗范围一致 |
| [单元布局密度](06-placement-density.png) · [引脚密度](07-pin-density.png) | 最终 80 MHz 交付 ODB |
| [布线拥塞](08-e1-routing-congestion.png) | E1 全局布线检查点 |
