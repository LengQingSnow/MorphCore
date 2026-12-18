# Physical implementation · 版图验收记录

[Full ZIP](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [完整交付包](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)
Paths in code refer to the unpacked archive. 文中所列路径以解压后的交付包为准。

## The final routing pass

The earlier route stalled with four shorts and one spacing error. A broader reroute reached 1,094 violations in iteration 10. The team kept that run as a comparison and returned to the saved placement. The local repair put 23 antenna diodes on free sites along existing wires. Fifteen tapped met1 directly, four reached met2 and four reached met3. The design also used two stronger drivers and local changes to wire and via positions.

OpenROAD then ran the last detailed routing pass (`reports/physical/detailed_route.log`) from pin access with four threads. These iteration numbers belong to that run alone.

| D8 iteration | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Core DRT markers | 73 | 75 | 75 | 7 | 1 | 1 | **0** |

第 4、5 轮只剩一处 met1 间距违例，涉及 `SRAM_CLK_LEAF_6_OUT14307` 和 VDD。第 6 轮日志出现 `stubborn tiles`，这一轮结束时违例数为 0。加入填充单元并导出后，又检查了天线、信号连通性和两条电源网。空的 DRC 和天线报告要结合[布线记录](../reports/physical/route.json)和导出日志 (`reports/physical/export.log`)一起看。

### From routing input to the filled core

The [DEF comparison](../reports/physical/route-continuity.json) starts **after** the local repair and ends after detailed routing and fill. It counts 94,247 existing instances, 152,436 new fillers and a final total of 246,683 instances. All original instances in this comparison kept their types and placements. Terminals on all 70,676 signal nets stayed the same. Routing records changed on 51 nets.

| View | Physical extent | Purpose |
|---|---|---|
| Core DEF (`def/morphcore_soc.def`) | 1,720 × 1,920 µm | Routed logic, local drivers, thirteen 1 KiB SRAMs and the core power grid |
| Wrapper DEF (`def/openframe_project_wrapper.def`) | 3,166.63 × 4,766.63 µm | OpenFrame user area with fixed boundary pins |
| Wrapper GDS (`gds/openframe_project_wrapper.gds`) | See the [stream log](../reports/integration/stream.json) for its outermost shapes | Exact layout used for the local checks |

The wrapper's DEF rectangle and its GDS bounding box describe different things. The latter includes boundary shapes beyond the nominal die rectangle. The reference-template XOR checks these against the provided boundary.

## Crossing the core boundary

一个容易漏掉的细节是两段金属看上去相接，实际可能还隔着一条细缝。这里同时检查网表连接、实际金属交叠和电源落点。

- **GPIO 3**. The met3 partial area ratio on the route to `hold14702/A` was 402.60 against a limit of 400. Moving the met4 jumper end by 0.60 µm brought the reported ratio to 394.98. The [joined antenna report](../reports/integration/joint_antenna.rpt) follows 11 receiver routes plus `resetb_l` through real connected cells. The wrapper projection (`reports/integration/antenna_projection.log`) checks routing at the user-area boundary. No credit is taken for diffusion in the external pad ring.
- **GPIO 40**. The original UART TX route ended 30 nm short of the core pin. Extending the met2 end by 175 nm produced a 140 × 145 nm overlap. The [connectivity report](../reports/integration/connectivity.json) records 20,300 nm² for `signal_contacts.uart_tx_o`. Cross-check all 20 signal interfaces with the [pin map](../verilog/dv/pin-map.csv). The input reset signal `resetb_l` goes through the physical buffer `u_resetbuf` before reaching `rst_ni` on `rst_buf_n`.
- **Power**. The GDS probe list (`reports/integration/physical_probes.csv`) covers 1,236 locations. It identifies 348 electrical groups and 348 physical clusters. The core has 278 met5 supply contacts, split into 138 for `vccd1` and 140 for `vssd1`. The [power-access table](../reports/integration/power_access.csv) lists the locations. The [boundary comparison](../reports/integration/pinout.json) checks 887 distinct terminals with 913 shapes against the template.

## Power estimate

[核心功耗报告](../reports/physical/6_final-power-estimate.rpt)的 Total 为 0.03390243 W，约 33.90 mW。这里用 TT 时序库和工具估算的翻转活动，Pad 行为零。它适合描述这次核心估算。开发板输入功耗还会受到外围负载、供电转换和实际运行程序影响。板级电源预算和实测功耗应另行记录。
