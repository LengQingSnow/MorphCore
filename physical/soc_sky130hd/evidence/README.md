# 单宏参考检查

记录整片接线前，单独对发布者的 `sram22_256x32m4w8.gds` 跑了项目固定版本的 ORFS SKY130HD KLayout DRC。原始 marker 数据库为 `macro.drc.lyrdb`，运行输出为 `macro-drc.log`。这里的计数来自 KLayout 分层数据库，并非把全芯片每个物理发生点展开后的总数。

| 规则 | 单宏 marker |
|---|---:|
| LI 最小宽度 li.1 | 15092 |
| LI 间距 li.3 | 425 |
| m1 对 mcon 的包围 m1.4 | 18 |
| LI 对 licon 的包围 li.5 | 4 |
| m2 对 via 的包围 m2.4 | 2 |
| 合计 | 15541 |

下载发布仓库提交 `de0a9a7cdabf941c807a5ab35864f80d97fccfea` 的 GDS（解压后）、LEF、TT Liberty、Verilog，与本工程四份视图逐字节核对。哈希见 `vendor-views-sha256.log`。用于 LVS 的原始晶体管级 SPICE 位于 `../reference`。[SRAM22 公开库](https://github.com/ucb-substrate/sram22_sky130_macros/tree/de0a9a7cdabf941c807a5ab35864f80d97fccfea/sram22_256x32m4w8)

SkyWater 对 81/2 层的定义为 SRAM 存储核识别标记。公开规则 li.1/li.3 列出的 0.14 µm 特例还要求指定单元名。是否在标记中和是否获准特例是两个不同的判断。厂商的已知问题专指 Magic 尚缺 SRAM 特殊 DRC 规则，不能用这句话宣布 KLayout 报错全部通过。[层定义](https://skywater-pdk.readthedocs.io/en/main/rules/layers.html) · [li 与金属规则](https://skywater-pdk.readthedocs.io/en/main/rules/periphery.html) · [SkyWater 已知问题](https://skywater-pdk.readthedocs.io/en/main/known_issues.html)

全片检查时保留原始分层报告，再对系统层、宏边界与宏内部做归属分析。原始 marker 数不能按 13 倍相减得出外部是否清洁。

## 两套工艺规则的对照结果（2026-12-03）

从 efabless 的 MPW 预检查版本取出完整 `sky130A_mr.drc`。用该规则读取同一份 SRAM GDS，开启前端、后端、离栅检查，并设 `sram_exclude=false`。在 `macro-mpw.lyrdb` 中可查到 244 类规则和 0 个 marker。用 `drc-control.py` 故意画两处错误，`control-mpw-summary.json` 记录普通区得到一处 li.1，SRAM 核内得到一处 li.8。`reference/sky130A_mr.drc` 的来源为 efabless/mpw_precheck 提交 `0941bdc1b62b5c3f99c8683bd11199d330af2ef3`。[efabless 预检查仓库](https://github.com/efabless/mpw_precheck/tree/0941bdc1b62b5c3f99c8683bd11199d330af2ef3)
