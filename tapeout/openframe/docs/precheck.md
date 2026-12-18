# OpenFrame precheck · 用户区版图预检

[Full ZIP](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [完整交付包](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)
Paths in code refer to the unpacked archive. 文中所列路径以解压后的交付包为准。

## Identify the checked input

This run uses the uncompressed wrapper GDS (`gds/openframe_project_wrapper.gds`). Match its SHA-256 with [the audit](../reports/precheck/audit.json). The precheck tool also records a SHA-1 in gds.info (`reports/precheck/logs/gds.info`). Both refer to the same file. The top cell is `openframe_project_wrapper`. The external carrier supplies the pad ring. See the platform's [submission process](https://chipfoundry.io/knowledge-base/submission-process) and [OpenFrame reference](https://github.com/chipfoundry/openframe_user_project).

解压后先运行 `python3 -B verify_release.py`。这一条只核对随包记录。要重新跑工具，请另建工作目录并保留归档，以便比较两次检查所用的版图、网表和规则。

## Local reproduction

| Input | Record |
|---|---|
| Checker | [cf-precheck 1.4.0](https://pypi.org/project/cf-precheck/1.4.0/) · installed versions (`reports/precheck/tools.log`) |
| Project | OpenFrame draft (`.cf/project.json`) · LVS settings (`lvs/openframe_project_wrapper/lvs_config.json`) · resolved sources (`reports/precheck/lvs-inputs.json`) |
| SKY130A | [release manifest](https://chipfoundry.github.io/ciel-releases/sky130/3e0e31dcce8519a7dbb82590346db16d91b7244f/manifest.json) · recorded assets (`reports/precheck/environment/pdk-manifest.json`) · archive hashes (`reports/precheck/environment/pdk-archives.sha256`) |
| Reference layout and rules | assembly inputs (`reports/integration/inputs.sha256`) · precheck inputs (`reports/precheck/environment/inputs.sha256`) |
| Results | [Default prefix](../reports/precheck/completed-rows.txt) · historical default log (`reports/precheck/logs/precheck.log`) · [independent KLayout LVS](../reports/klayout/chip/hierarchical-match.json) · CVC (`reports/klayout/oeb/cvc.oeb.report`) · [separate ROM check](../reports/precheck/hierarchy/audit.json) |

In Linux, install matching versions of the executable and Python dependencies. Set `PROJECT` to a working copy, `REPORTS` to a fresh result directory, `GOLDEN` to the reference Caravel tree with `gds/openframe_project_wrapper_empty.gds`, and `SKY130A` to the directory containing `libs.tech` and `libs.ref`. The checker writes metadata in its working copy. This release used a read-only input tree and a separate writable copy of the draft metadata.

```bash
python3 -Bu -m cf_precheck -i "$PROJECT" -o "$REPORTS" -c "$GOLDEN" -p "$SKY130A"
```

The interrupted local run used the default OpenFrame sequence, a four-CPU Docker quota and a 6,550 MiB memory limit. No check list or project exclusion was passed. The default sequence uses KLayout for geometry checks and Magic for LVS extraction. The additional full-chip Magic DRC option is separate. The release includes tool versions, input hashes and results. It does not embed the EDA container or full PDK.

工艺记录 (`reports/precheck/logs/pdks.info`)里有一行 `SKY130A PDK unknown`。预检程序在元数据里找整套 `reference.skywater_pdk`，这份发行版按组件记录来源，没有这个总字段。原始元数据 (`reports/precheck/environment/nodeinfo.json`)里的 `commit.open_pdks` 是 `3e0e31dcce8519a7dbb82590346db16d91b7244f`。标准单元和 I/O 的版本分别见 `stdcells.sky130_fd_sc_hd` 和 `iocells.sky130_fd_io`。预检环境清单覆盖 2,923 份文件，路径相对于当时的工具目录。项目根目录的 SHA256SUMS (`SHA256SUMS`) 对应本次交付的文件。

## Recorded results

**本次交接范围**为 OpenFrame 用户区。复核从 [KLayout 说明](../independent_lvs/README.md)开始。默认 cf-precheck 的前 11 项有独立日志，原第 12 项在 Magic 提取时中断。后续改用 KLayout 完成独立 LVS，CVC 复用该次提取的 SPICE，ROM 在[单独的官方检查](../reports/precheck/hierarchy/audit.json)中通过。25 条 GPIO 提示都对应设置为模式 0 的空闲引脚，见逐项说明 (`reports/klayout/oeb/cvc.oeb.report`)。

This archive records a local engineering review. The platform's default precheck has no completed verdict. The independent KLayout comparison uses a project-specific SKY130 extraction deck. The handoff retains the carrier interface, the full transistor references, all warnings and the draft project metadata. Run `python3 -B verify_release.py --require-cf` to request the separate platform criterion. It will report that the default run is incomplete on this archive.

| Evidence | Status | Where to check |
|---|---|---|
| Default OpenFrame sequence | First 11 complete. Incomplete at step 12. | [Recorded PASS rows](../reports/precheck/completed-rows.txt), LVS log (`reports/precheck/logs/LVS_check.log`) |
| Independent KLayout user-area LVS | Completed separately | [Extraction, comparison and reproduction](../independent_lvs/README.md) |
| OpenFrame OEB | cf-precheck OEB with CVC and KLayout-derived SPICE | CVC console (`reports/klayout/oeb/oe-stage.log`), GPIO report (`reports/klayout/oeb/cvc.oeb.report`) |
| ROM image | Separate official subset | ROM log (`reports/precheck/hierarchy/logs/precheck.log`), [firmware comparison](../firmware/compare_image.py) |

## What needed review

日志里会看到 `ERC check failed (stat=4)`。在本次锁定的 cf-precheck 1.4.0 中，`run_oeb_check` 完成全部端口检查后，在只有告警时返回 4，发现错误时返回 6，CVC 未正常结束时返回 5。上层的 `config.py` 对 4 记录告警，返回通过。我们另外检查了底层解析日志、完整器件计数、44 行 GPIO 配置和每个告警的引脚编号。可对照运行记录 (`reports/klayout/oeb/oe-stage.log`)和原始 CVC 日志 (`reports/klayout/oeb/OEB_check.log.gz`)。

CVC 在 GPIO 1、4、17–35、38、41–43 上报告 `missing analog connection to analog gpio`。逐行对照 [gpio_modes.csv](../verilog/dv/gpio_modes.csv)，这些引脚的 `macro_port` 都是 `unused`，模式为 0，输出关闭、数字输入禁用。检查程序会把任何落在其他引脚上的告警当成待查问题。GPIO 37 用输入上拉模式，DM 为 111，弱上拉使 OEB 为低，输入接收保持开启。GPIO 40 是 UART TX。实物接线请按[引脚表和启动步骤](bringup.md)执行。

The shell-only and full-user-area tests answer different questions. The former independently checks exact conductor overlap, continuity, tap geometry and supply landing points. The latter includes the core and its devices. Physical review of the carrier, bank supplies, packaging and the platform's own submission gate belongs to the selected shuttle. No carrier-specific waiver is implied.

### Magic layer and boundary messages

The records below occur in stored GDS masters. The thirteen memory instances reuse one SRAM master. Run `python3 -B reports/precheck/review_geometry.py` to verify the counts and compare each blockage against the DEF. The script (`reports/precheck/review_geometry.py`) uses only the Python standard library.

| Layer / datatype | Master | GDS boundaries | Interpretation |
|---|---|---:|---|
| 14/0 | morphcore_soc | 20 | Exact coordinate match to the 20 soft placement blockages in the core DEF (`def/morphcore_soc.def`) |
| 22/21 | SRAM22 | 78,344 | cfom mask add |
| 22/22 | SRAM22 | 34,432 | cfom mask drop |
| 33/43 | SRAM22 | 109,540 | cp1m mask add |
| 64/44 | SRAM22 | 8,816 | pwell drawing in the local SKY130HD technology map |
| 92/44 | SRAM22 | 11,436 | ncm drawing |
| 115/43 | SRAM22 | 21,732 | cli1m mask add |

See [SkyWater's layer reference](https://skywater-pdk.readthedocs.io/en/main/rules/layers.html) for mask names. The assignment of 14/0 to soft blockages was checked for this export. Other layouts may use a different mapping. Magic reports these pairs as unknown during import. The GDS retains the shapes. They have zero added or removed area on the six SRAM pairs in the [variant audit](../support/sram22/variant_audit.json) and zero geometric XOR after [wrapper assembly](../reports/integration/sram22_xor.json). This verifies preservation. The electrical comparison covers what the extraction model recognizes.

Magic reports that the SRAM boundary was redefined. The master has 208 records on 81/4, a layer included in the technology's boundary definition. The separate SRAM checks compare both polygons and labels. Magic's off-grid message refers to its own import grid. A scan of XY records on the archived stream found ten text anchors and two rectangular p-well pin markers on 122/16 off the 5 nm grid. The latter belong to `sky130_fd_sc_hd__a2111o_1` and `sky130_fd_sc_hd__a2111oi_1`. No routing path coordinate or cell origin was off that grid. KLayout's off-grid rule reported zero violations. The original GDS was preserved unchanged.

### Device extraction and physical connectivity

The LVS configuration (`lvs/openframe_project_wrapper/lvs_config.json`) uses the OpenFrame template's `analog` extraction mode. The extractor can join top-level ports by name. The additional [geometric check](../reports/integration/connectivity.json) verifies the physical connections, including digital supply landings and the 20 signal interfaces. There are no project-specific `LVS_IGNORE` entries. The SKY130A base setup abstracts fill, fake-diode and tap cells. SRAM22 and the dedicated clock/reset cell have explicit transistor-level references. See the [SPICE comparison method](../spi/lvs/LVS_REFERENCE.md) and [custom driver checks](../support/morph_leaf_x32/README.md).

想核对 SRAM 的终端提示，可以运行 `python3 -B support/sram22/feedback_audit.py`。它把参考电路、独立提取的电路和本次用户区提取的 SRAM 母版放在一起，逐类比较器件数量、沟道宽度和长度，并按网络统计漏源同接的器件。三份记录都对应 99,565 个 MOS。22,514 条提示分布在 17,448 个节点上。这个核对解释了提示的来源，本次用户区 GDS 的最终连线以[独立层级 LVS](../reports/klayout/chip/hierarchical-match.json)和[端子核查](../reports/klayout/partition.json)为据。
