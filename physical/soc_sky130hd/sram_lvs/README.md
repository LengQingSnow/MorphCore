# SRAM22 1 KiB 宏的晶体管级 LVS

本实验检查实际用于 MorphCore 的 `sram22_256x32m4w8.gds`。其外部接口含 82 个端口。完整 SoC 需要另外确认 13 个宏在顶层的实例、引脚和电源连接；这份报告只对这颗共享的物理母版负责。

## 为什么第一次多出 388 个网

Magic 先逐单元解释原始 GDS，再在 Magic 内展平时，派生的接触类型会提前确定。第一次从几何抽取的网表有 19,960 个网，发布方有 19,572 个。Netgen JSON 表明，布局侧多出的 388 个网分别是 260 个 NMOS 和 128 个 PMOS 单独的源/漏端。用 KLayout 回到原始掩膜，在这 388 个扩散岛上逐个检查，全部有 licon、重叠的局部金属 LI，并经 mcon 接到 M1。每处检测到 2、3 或 7 个 licon。完整物理坐标在 [contact-audit.json](results/contact-audit.json)。

因此先用 KLayout 按 GDS 层号、用途号、实例变换整理所有多边形，再由 Magic 解释扩散、栅和接触。布线及晶体管多边形保持原样。将两个 GDS 重读逐层做 XOR，40 个层/用途组合的差集面积均为零，1,480 条顶层文字标签及其位置保持一致。这次比较两侧均为 **19,572 个网、74,092 个按工艺规则归并后的晶体管**。[掩膜 XOR 记录](results/preflatten-xor.json) · [展平后的原版对照](results/mask-flat-netgen.log)

## 为什么还要核对专用器件名称与管宽

1. **四端保留的 PMOS 旧名。** OpenPDKs 的 Netgen 文件列出 `special_pfet_pass` 是兼容旧设计的名称，Magic 的 SRAM PMOS 抽取为 `special_pfet_latch`。在发布方副本中只改八个 primitive 模板的模型字段。短栅的四个模板 L=0.025 µm，常规的四个模板 L=0.150 µm；四个端子、沟道宽长和 multiplicity 全部保留。[OpenPDKs 历史记录](https://www.opencircuitdesign.com/open_pdks/history.html) · [转换记录](results/model-alias.log)
2. **两类接地 strap。** 原理图的 `sram_sp_horiz_wlstrap_p2/X0`（561 颗）和 `sram_sp_rowtapend_replica/X0`（8 颗）使用普通 `nfet_01v8`。这 569 颗实际 GDS 器件均落在 DIFF ∩ POLY ∩ NSDM ∩ COREID(81/2) 中，Magic 的正规 SKY130A 规则将这种较宽 SRAM NMOS 认作 `special_nfet_latch`。层级展开逐个确认 D/G/S/B 都接 VSS，宽 0.42 µm、长 0.15 µm。在电路副本中仅更正这两个模板的工艺型号。归并后原先看到的一颗模型类别差异来自这 569 颗并联等效器件。[参考端子核对](results/strap-audit.json) · [原始掩膜 569 处逐点核对](results/strap-gate-audit.json)
3. **读出放大器的并联管指。** 每列 11 个读出放大器 MOS 模板，32 列共有 352 组。发布档用 `nf=2` 或 `nf=4`；Netgen 的这版工艺设置在比较时删除 `nf`。因此拓扑唯一匹配时，仍会报告管宽差 2 倍或 4 倍。回看设计者上游 auCDL，`XTAIL` 的每指宽度为 1.68 µm，设置为 `m=2 mult=2`，物理总宽度应为 6.72 µm。脚本对所有 11 个模板核对原始端子、每指宽度、长度及 `m × mult`，再把各指写成明确的并联四端 MOS。工艺文件对 L/W 的检查及容差一直开启。[上游原始读出放大器](upstream-senseamp.spice) · [auCDL 固定来源](https://github.com/ucb-substrate/sram22/blob/6ec35d5acc777eeaa199730d7976554e3b3fc50c/tech/sky130/spice/sramgen_sp_sense_amp.spice) · [审计记录](results/fingers-audit.json)

这些处理都在新参考文件中完成，原始 GDS 与发布方 SPICE 保存在原位置。项目的工艺母版 GDS SHA-256 是 `fdce2603a8750c3ac24d950c67255d58fde1647e98bb45255376a55f94e440ed`；发布方 SPICE 是 `e962c0993633163fec4506be8a9cc25af0f00bafcd0d2073af517fef2105bcdb`。[版本与工艺规则 SHA-256](results/macro-inputs.sha256)

## 复现顺序

在 OpenROAD-Ubuntu-22.04，进入本目录。WSL 侧测试依赖 gcc、make、Tcl/Tk 和 X11 开发包、zstd；图形操作复用本机 `morphcore-orfs-agent:local` 中的 KLayout。脚本将工具编译到 Linux 用户目录 `~/projects/morphcore-sram-lvs/binroot`。

~~~bash
bash setup.sh
bash run-mask-flat.sh
bash compare-strap.sh
bash compare-final.sh
python3 verify_results.py
~~~

`setup.sh` 固定 Magic、Netgen 和 Volare 的版本及工艺归档哈希。复现早期 388 个差异时用 `run-flat.sh`；当前比较预先展平 GDS，再运行独立的 Magic 和 Netgen。等效归并之后器件数减少，比较报告中应同时查总网数、六类 MOS 的计数、82 个端口、拓扑和器件属性。Netgen 命令退出码本身不足以作为验收结果。CLK 故意错接 WE 的负例，以及将每列 SWOP 的一指由 1.00 改为 0.50 µm 的负例，用于分别验证工具能检出拓扑错和宽度错。

## 与全片层级 LVS 衔接

在宏级晶体管验证通过后，SoC 使用同一 GDS 母版、同一版 82 个外部端口。整片需要单独比对实际路由提取的实例与接线，每个外部信号和供电连接均应匹配。若将这颗宏作为单独核验过的子电路复用，接口级的顶层结论要和本页的宏级结论同时引用。仅有顶层黑盒通过时，不能据此推断另一版 SRAM 内部也已通过。

## 最终判定与反例

2026-12-03 的最后一轮，Netgen 打印 **Circuits match uniquely**。原始 GDS 与按上述来源整理的参考电路共有 **82/82 个同名匹配引脚、19,572/19,572 个网、74,092/74,092 个归并后器件**。六种器件分类的计数分别相同。坏网组、坏器件组、属性错误均为 0。故意将一次 CLK 接到 WE，Netgen 检出拓扑与端口不匹配；只缩小一根 SWOP 管指的宽度，拓扑和 82 个端口继续匹配，但出现 **32 个**宽度错误（每列 1 个）。[机器可读结论](results/verdict.json) · [正例完整比较](results/final-comparison.log.gz) · [错连负例](results/shorted-comparison.log.gz) · [管宽负例](results/wrong-width-comparison.log.gz)

如需重新生成三项几何证据，执行 `bash check-geometry.sh`。这需要先生成 jobs/mask-flat 中的展开 GDS 和 Magic .ext。工具比较使用默认 SKY130A Netgen 对尺寸的 1% 容差。独立几何和故障注入让连接与属性均可审核。

可交给全片 LVS 的参考文件为 `~/projects/morphcore-sram-lvs/jobs/mask-flat/reference-final.spice`，项目中同时保存了 gzip 归档。解压后的 SHA-256 为 `9083a97e93bd76b71220ffa636a3837d7f4dbd2d338004f1cf4d88ce4e12e825`。参考归档、项目声明的原版失败及验证过的修订稿应分别引用。工艺编译器确认使用 [OpenPDKs/Volare 的固定发布版](https://github.com/chipfoundry/volare/releases/tag/sky130-0fe599b2afb6708d281543108caf8310912f54af)。

