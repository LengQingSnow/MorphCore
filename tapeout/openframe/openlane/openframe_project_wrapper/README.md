# OpenFrame assembly · 用户区顶层复建

[Full ZIP](https://github.com/LengQingSnow/MorphCore/releases/download/openframe-50mhz-20261218/MorphCore_OpenFrame_SKY130A_50MHz_KLayout_20261218.zip) · [完整交付包](https://github.com/LengQingSnow/MorphCore/releases/tag/openframe-50mhz-20261218)
Paths in code refer to the unpacked archive. 文中所列路径以解压后的交付包为准。

The user wrapper uses fixed OpenFrame geometry and a custom OpenROAD, Yosys and KLayout flow. The executable entry for this design is [rebuild.py](rebuild.py). It starts from the routed core in support/physical_core (`support/physical_core`) and def (`def`), preserving the verified standard-cell and SRAM placements. The original design inputs are mounted read-only. Rebuilding consumes a new working directory, never the archived package as its output.

## How the files fit together

1. [Fixed I/O boundary](fixed_dont_change/openframe_project_wrapper.def) and reference (`support/openframe/openframe_golden.def`) define the carrier interface. [Macro locations](inputs/macro.cfg) use micrometres. The core lower-left corner is at (1250, 950), orientation N. The two digital supply bridges have separate placements.
2. [Yosys](recipe/elaborate.ys) reads the powered RTL and IP. [Routing](recipe/route.py) maps the 20 signal ports to the tile. The starting LEF in `inputs/` describes the macro interface. The delivered core abstract (`lef/morphcore_soc.lef`) also contains the landing geometry produced by this routing step.
3. [OpenROAD](recipe/extract.tcl) checks the routed wrapper and writes its DEF, ODB, netlist and SPEF. The [wrapper antenna model](recipe/antenna_projection.py) and the [joint model](recipe/antenna_joint.py) have different scopes. The latter follows the actual core inputs and reset through the placed cells and antenna diodes. It excludes external pad diffusion.
4. [Streaming](recipe/stream.py) combines core, carrier template boundary, bridge cells, reset row and top wiring. [Normalization](recipe/normalize_sram.py) flattens only the internal hierarchy of the SRAM master. All 13 placements remain. Layer XOR and master labels are checked. [Geometry verification](recipe/verify_gds.py) walks the resulting physical connections. [Audit](recipe/audit.py) compares them to the intended nets.
5. The shell check is only a diagnostic. Refer to the [full precheck audit](../../reports/precheck/audit.json) for the integrated GDS that was actually checked.

## Run from the release root

Use Python 3.10 or later and Docker with Linux containers. Supply the unmodified `sky130A_mr.drc` deck from cf-precheck 1.4.0. Its hash is checked against the original inputs (`reports/integration/inputs.sha256`). The image must already be present as the exact ID recorded in the script. It contains the ORFS SKY130HD platform, Yosys, OpenROAD and KLayout. The script makes no download or upload.

```bash
python3 -B openlane/openframe_project_wrapper/rebuild.py --deck "$DECK"
python3 -B openlane/openframe_project_wrapper/rebuild.py --deck "$DECK" --out ../morphcore-rebuild
```

The first command only validates the release and inputs. The second produces a separate assembly and compares the GDS record stream, ignoring only the dates and times stored in BGNLIB and BGNSTR. Use the unmodified GDS file and its actual SHA-256 for formal handoff. A new assembly requires its own physical verification if selected for delivery.

## 中文说明

这一步从已经布好线的核心开始，按 OpenFrame 固定的端口位置接外围。核内走线和 13 颗 SRAM 的位置会保留下来。上面第一条命令用来核对依赖，第二条才开始复建。输出目录必须在交付包外。脚本沿用实际工程的 OpenROAD 流程，直接运行 `rebuild.py`，无需用通用 OpenLane 示例工程覆盖这套配置。

验收时请先对照 SHA256SUMS (`SHA256SUMS`) 核对原始文件。版图重建时 GDS 写入时间可能不同，复建脚本的二次比较仅忽略 GDS 的两个日期字段组。正式交付的文件以 gds/openframe_project_wrapper.gds (`gds/openframe_project_wrapper.gds`) 和对应的完整哈希为准。
