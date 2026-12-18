# Independent LVS · 怎么确认交付的 GDS 和电路一致

[Full ZIP](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [完整交付包](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)
Paths in code refer to the unpacked archive. 文中所列路径以解压后的交付包为准。

**Compared top cell** `openframe_project_wrapper` · **KLayout** 0.30.12 · **GDS** openframe_project_wrapper.gds (`gds/openframe_project_wrapper.gds`)

这次检查从同一个 GDS 往下追踪到 MorphCore 的 13 颗 SRAM、专用时钟和复位驱动器、标准单元和晶体管。芯片载板提供的外围焊盘环不在该 GDS 中。先看[原生层级比对](../reports/klayout/chip/hierarchical-match.json)和[连接核查](../reports/klayout/partition.json)，再根据下面的步骤定位具体证据。

## 1. Which sources were compared?

The physical input is the assembled user-area GDS, SHA-256 `594cb073c0ff710840fa4d86d14716a8d6f52ab72c244af36ca2071ed83efc45`. The reference combines the [powered wrapper](../verilog/gl/openframe_project_wrapper.v), powered core (`verilog/gl/morphcore_soc.v`), [SKY130HD SPICE](../independent_lvs/reference/sky130_fd_sc_hd.spice), SRAM22 transistor reference (`spi/lvs/sram22_256x32m4w8.physical.spice`) and custom driver (`spi/lvs/morph_leaf_x32.spice`).

[OpenDB export](recipe/export.tcl) supplies instance identities, origins and orientations. A [separate parser](recipe/gold.py) first checks every exported pin and wrapper alias against Verilog. The layout side reads GDS geometry through [KLayout](https://www.klayout.de/doc/manual/lvs_overview.html). Placement coordinates pair unlabelled cell instances with the reference, but actual connectivity comes from extracted conductor clusters. The two OpenFrame bridge cells have empty logical bodies. Their conducting metal is checked at the parent level.

## 2. Why are there two device tables?

The raw KLayout database (`reports/klayout/physical/derived.l2n.gz`) is the geometry and hierarchical connectivity record. The [rule file](recipe/physical.lvs) uses the SKY130 layer mapping and treats the two 66/15 poly regions on a constant cell as resistor boundaries. The 66/15 shapes keep the constant outputs separate from the supply nets. The [device pass](recipe/masks.py) enumerates gate polygons and reads terminals on the corresponding diffusion, gate and body layers. The resulting device tuples (`reports/klayout/devices/geometry-devices.tsv.gz`) are the input to the electrical comparison. The raw database alone does not include every device in the comparison.

**Why resistor boundaries matter.** In a separate control extraction (`reports/klayout/faults/unsegmented-poly.log`) on this same GDS, we treated all 66/20 polysilicon as a wire. That merged HI with VPWR and LO with VGND in each of the ten constant cells. It made ten driven data nets appear connected directly to VSS, including `net14290`. See the ten affected connections (`reports/klayout/faults/unsegmented-poly.json`) and control deck (`reports/klayout/faults/unsegmented-poly.lvs`). The release comparison instead reads the resistor marker at each location and compares two terminals, model, width and length to the cell SPICE. The GDS and the reference netlist stayed unchanged. The [terminal trace](../reports/klayout/constant-outputs.json) lists the separate source and receiver cluster IDs for each net. Recheck it with `python -B independent_lvs/recipe/trace_constant.py`.

| Per SRAM22 master | Count | How it is checked |
|---|---:|---|
| MOS in the raw MOS4 extraction | 60,433 | Gate centers, terminal clusters, dimensions and layout masks |
| Additional p-channel gates in the SRAM implant region | 34,432 | Gate geometry in the COREID / NCM region |
| n-channel gates with one diffusion-side warning | 4,700 | Each warning must match the physical gate center and observed diffusion |
| Total MOS | 99,565 | Every physical gate counted exactly once, then compared to SPICE |

这三个数相加才能得到单颗 SRAM 的器件总数。遇到单侧扩散区时，检查程序从版图读取该扩散区的节点，把源极和漏极接到同一个节点，再对照电路参考。另一些器件虽然两侧都画了扩散区，但两侧在别处连在一起。所以整颗 SRAM 里源漏同网的器件有 22,514 个。详见[按掩膜统计的结果](../reports/klayout/devices/geometry-summary.json)、[参考电路的来历](../spi/lvs/LVS_REFERENCE.md)和[单颗 SRAM 的交叉检查](../support/sram22/README.md)。

For regular HD cells, narrow n-channel gates are checked against the 81/4 marker. The program counts physical antenna diodes using their marked diffusion area and perimeter. Model identity includes the device type and drawn dimensions. The complete set of 246 distinct leaf types contains 103,602 devices. Repeating each cell according to the actual placement gives **2,066,988 devices** in the active hierarchy, including 2,064,229 MOS, 2,739 diodes and 20 poly resistors.

## 3. How does the comparison handle repeated cells?

1. [Map the nets](recipe/witness.py) by named ports and the surrounding transistor terminals. For the many repeated SRAM cells, solve the remaining symmetric components and independently compare the two multisets of device connections. Drain and source may exchange on symmetric MOS devices. Gate and body retain their roles. Parallel copies are counted.
2. Verify the mapping with [KLayout NetlistComparer](https://www.klayout.de/doc/code/class_NetlistComparer.html). Required net pairs use `same_nets` with `must_match`. Check both the 246 individual masters (`reports/klayout/compare/leaf-compare.json`) and the integrated hierarchy (`reports/klayout/chip/run.log`).
3. Compare [the partition of all parent terminals](recipe/boundaries.py) in both directions. A reference net split across two physical clusters indicates an open. Two independent reference nets on one cluster indicate a short. An intentionally unused terminal must remain isolated.

| Scope | What to look for |
|---|---|
| Core | 246,683 placed instances, 1,191,691 terminals, 70,678 connected nets including power and ground, 391 intended unconnected terminals |
| Memory | 13 instances, 82 terminals each, with individual bus indices |
| User wrapper | 8 placements, including the processor, 5 reset-row cells and 2 passive bridges |
| External interface | 887 named ports on 913 physical landings and 563 loopback aliases |

KLayout 在全片提取时会把共用 p 型衬底的部分几何归到父层。填充单元、天线二极管和常量源这六种母版，可能在母版内部看不到单独的 `VNB` 端子。我们从原始 GDS 读取 64/59 的 `VNB` 文字，核对它是否位于 122/16 标记内。再把标记按每个实例的朝向和坐标投到父层，检查整块标记是否落在实际接到地网的衬底上。二极管还要覆盖整个 N+ 区及其到标记之间的衬底。详见[几何算法](recipe/well.py)和按母版统计的覆盖记录 (`reports/klayout/probes/bulk.json`)。外壳的独立 [KLayout 几何检查](../reports/integration/connectivity.json)还核对两个接触单元的扩散区域、接触孔和复位行电源。

### Why do 325 logical nets give 348 probe groups?

Twelve carrier-only rail names occur at several physically separate edge locations. Treating each of those landings separately adds 22 groups. The internal node between the two inverter stages of the reset buffer adds one more. That gives 325 + 22 + 1 = 348. The probe schedule (`reports/integration/physical_probes.csv`) includes 1,236 positions. It checks 913 outer boundary points, 20 core signal contacts, 278 core power contacts and 25 reset-row points. The bridge map (`reports/klayout/probes/bridges.json`) identifies the rail on each of the six met3 bands by coordinate. The middle band belongs to the opposite rail on each bridge.

## 4. GPIO check and negative controls

The CVC input (`reports/klayout/spice/openframe_project_wrapper.gds.spice.gz`) uses mask-derived devices and the layout's inter-cell net IDs. It represents two names on the same conductor by a zero-ohm alias for CVC. The 22 extra landings on unused carrier rails have no user device attached and are recorded separately. This is a connectivity netlist, with no extracted interconnect delays.

The OpenFrame OEB run (`reports/klayout/oeb/oe-stage.log`) uses cf-precheck's own OEB entry point. It detects the existing SPICE input and invokes `run_oeb_check --noextract`. Read the complete GPIO report (`reports/klayout/oeb/cvc.oeb.report`) alongside [the pad configuration](../verilog/dv/gpio_modes.csv). There are 0 errors and 25 warnings. Each warning is for an unused mode-0 GPIO with no analog load. The active ports consist of nine direct inputs, UART RX with its pull-up, and nine driven outputs.

在断开处理器的故障样本 (`reports/klayout/faults/no_core.report`)里，CVC 能指出 9 路输出缺失，还会提示 10 路输入没有接收端。这个试验只改了临时网表。另一个反相器试验 (`reports/klayout/faults/inverters.log`)将第二级输入接到电源，层级比对拒绝了错误连接。表格复核还会故意对调 SRAM 的两根数据输入，并把一根管子的宽度改动 1 nm，确认两种错误都能被发现。

## 5. Reproduce the checks

Run from the extracted project root with Python 3.10 or later. The first two commands use the standard library only. The second repeats the device and pin comparison from the archived tables. It writes a small scratch report outside the release.

```bash
python3 -B verify_release.py
python3 -B independent_lvs/recipe/audit_tables.py
python3 -B independent_lvs/recipe/test_partition.py
```

To recompute using KLayout, first make the recorded offline EDA image (`reports/klayout/image.lock`) available to Docker locally. Choose **one** replay mode. Omit `--extract` to start at the saved connectivity database. Pass it to start directly at the GDS. The output path must be new. Allow several hours for extraction and use a host with sufficient RAM and free disk space. Stages run in order with a four-CPU quota. Several KLayout operations use one active CPU.

```bash
python3 -B independent_lvs/recipe/replay.py --out ../mc-from-database
python3 -B independent_lvs/recipe/replay.py --extract --out ../mc-from-gds
```

For the additional CVC check, append `--kit /path/to/offline-kit` to a replay. The kit contains `pdk/sky130A`, cf-precheck 1.4.0 in `runtime/site`, the unpacked tools under `runtime/bin` and `runtime/binroot`, and shared libraries under `runtime/support`. Match the CVC inputs (`reports/klayout/oeb/input.sha256`) and tool manifest (`reports/precheck/environment/inputs.sha256`). The archive includes the design-side inputs and rule scripts. It does not bundle the Docker image or the full tool installation. For the platform's own sequence and its current status see [precheck notes](../docs/precheck.md).
