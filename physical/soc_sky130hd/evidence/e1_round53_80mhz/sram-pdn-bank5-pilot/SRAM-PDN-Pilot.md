# MorphCore 80 MHz · SRAM bank 5 电源网局部对照

基于 80 MHz 第 53 轮归档的 `memory.g_bank[5].u_mem`。使用实际旋转方向和原 SRAM GDS。在已定位的冲突位置，从整片 DEF 取两条 VDD、两条 VSS 的 met5 横向条带及对应的 18 组 met2 至 met5 叠层过孔。局部 DEF 保留坐标与原过孔定义，测试窗口左右加独立 met5 母线，给同名条带供电。

| 方案 | VDD / VSS 过孔组 | 独立 DRC | OpenROAD 供电连通 | GDS 原 18 个 met2 点 |
| --- | ---: | --- | --- | ---: |
| 原始几何对照 | 10 / 8 | `m4.2` 14 条，`via4.2` 14 条 | VDD、VSS 均通过 | 18 / 18 |
| 错开落点 | 10 / 8 | 0 | VDD、VSS 均通过 | 18 / 18 |
| 稀疏接入 | 5 / 4 | 0 | VDD、VSS 均通过 | 18 / 18 |

三个布局均重新导出 GDS，使用同一套项目 MPW deck 的 244 个规则类别，启用 FEOL、BEOL、offgrid 和 SRAM 区域检查。独立 GDS 检查从 met2 至 met5 抽取几何，VDD/VSS 得到两个不同连接簇。逐个复核全部原始采样位置和各版本实际保留的接点。

- **错开落点。** 相邻接点隔一个沿 SRAM 的纵向 met2 电源条移动 2.72 µm。测试条带上局部 met5 从 1.60 µm 增到 4.32 µm，以覆盖错开的两排 `via4` 及其包围。18 组过孔都保留，移动后的接点仍落在对应原宏 LEF 的同一供电图形上。
- **稀疏接入。** 每条 met5 带上隔一个接点放一组过孔。下一条同极性带交替使用另一组位置。接点数从 18 降到 9，5 根 VDD 和 4 根 VSS 的纵向 met2 供电条仍覆盖。GDS 复核确认被省略接点的原位置也从其他接点连到相应电源。

[原始 DRC](original/summary.json) · [错位版 DRC](stagger/summary.json) · [稀疏版 DRC](reduced/summary.json) · [错位版 GDS 连通](stagger/actual-connections.json) · [稀疏版 GDS 连通](reduced/actual-connections.json)

**选择。** 先把错位版扩展到 bank 5 的全部条带。它保留了局部接入数量。扩展时对照上层走线资源、信号与供电几何间距，以及宏的供电压降。若局部加宽碰到可布线资源瓶颈，稀疏版可作对照。此次连接检查覆盖一个真实 SRAM 母版和其中四条采样供电带，供电压降与其余区域的 DRC 仍待验证。

源第 53 轮归档和 80 MHz 包的完整性由验收记录和校验清单追溯。单宏试验独立保存，工程的整片 ODB、PDN 脚本和约束保持原值。
