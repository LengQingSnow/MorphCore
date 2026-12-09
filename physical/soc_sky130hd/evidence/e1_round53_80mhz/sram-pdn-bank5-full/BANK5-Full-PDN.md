# MorphCore 3.12｜SRAM bank 5 整宏供电修复验证

基准为 E1 第 53 轮 ODB 对应的 80 MHz 布局。实验取出 bank 5 的整个 SRAM 宏、31 条 met5 供电条带和 2,226 组原有跨层接点，用两侧同网供电条做独立测试。宏内测试用原始 SRAM GDS，并沿用 DEF 中的过孔定义。bank 5 宏在 DEF 中为 R90，核查范围为 x = 1,385.000–1,676.640 µm、y = 740.000–1,162.880 µm。VDD 有 16 条供电条带、1,121 组接点，VSS 有 15 条、1,105 组。

## 验证结果

| 版本 | 整宏独立 MPW DRC | OpenROAD 电源连通 | GDS 接点核对 | VDD 最差压降 | VSS 最差抬升 |
| --- | ---: | --- | --- | ---: | ---: |
| 原版 | 3,723 | 两网通过 | 2,226 / 2,226 | 0.462 mV | 0.592 mV |
| 初版错位 | 2 | 两网报错 | 2,226 / 2,226 | — | — |
| 约束底层金属包围 | 0 | 两网通过 | 2,226 / 2,226 | 0.318 mV | 0.387 mV |
| 约束底层包围并给信号线留空间 | 0 | 两网通过 | 2,226 / 2,226 | 0.318 mV | 0.386 mV |

原版的 3,723 个标记由 1,860 个 `m4.2` 和 1,863 个 `via4.2` 组成。把相邻过孔错开后，这两类标记消失。初版还剩两个 `m2.1`，OpenROAD 也发出了 9 条 `PSM-0043` 告警。检查 DEF、LEF 和 GDS 后发现，有些过孔的中心仍在原引脚上，但底下 met2 的金属包围伸出了原引脚区域。GDS 提取仍能分开两条电源网。把整个底层金属包围纳入新落点的筛选后，独立 DRC、OpenROAD 连通性和 GDS 连通性都通过。

压降用 OpenROAD PDNSim 做同条件对照。两版使用相同的供电点、1.8 V 电压和 1.80 mW 宏负载，折合 1 mA。表里的数字描述这段供电网在该假定负载下的结果。

## met5 上的布线代价

31 条供电条带原来各宽 1.60 µm，错开后有 28 条宽 3.64 µm，3 条宽 5.68 µm。合计宽度从 49.60 µm 增至 118.96 µm，在宏内多占约 20,228 µm² 的 met5 金属面积。

从原版 DEF 筛查到 16 段普通 met5 平面走线，其中一段 `net12786` 穿过 bank 5。它的中心位于 y = 817.700 µm。按 1.60 µm 信号线宽估算，原版与相邻 VSS 条带的边到边间距是 2.82 µm。首个连通性通过的错位版将间距压到 0.78 µm，低于筛查所用的 1.60 µm。把这条 VSS 的加宽方向翻到另一侧后，间距恢复到 2.82 µm。最终 113 组接点沿 y 向下错开 2.04 µm，857 组向上错开 2.04 µm，1,256 组沿用原落点。

## 结论与证据

建议采用 `stagger_signal_clear` 作为推向其他 12 颗 SRAM 的试验版。逐颗筛查过孔落点时，也应把原有信号和相邻供电形状纳入检查。单宏 GDS 用于验证宏及其电源接点。整片 DEF 的信号线宽筛查是几何预检，整片合并后的独立 DRC、供电网络和布线影响还要在整片副本上验证。

- [原版 DRC](original/summary.json) · [原版压降](original/power-ir.log)
- [初版 DRC](stagger/summary.json) · [初版电源告警](stagger/power-ir.log) · [初版 GDS 连通](stagger/gds-connections.json)
- [底层包围约束版 DRC](stagger_enclosure/summary.json) · [该版 met5 筛查](m5-screen-enclosure.json)
- [最终版 DRC](stagger_signal_clear/summary.json) · [最终版 GDS 连通](stagger_signal_clear/gds-connections.json) · [最终版压降](stagger_signal_clear/power-ir.log) · [最终版 met5 筛查](m5-screen-signal-clear.json)
- [输入文件 SHA-256](source.sha256) · [基准 ODB SHA-256](baseline-odb-verified.sha256)
