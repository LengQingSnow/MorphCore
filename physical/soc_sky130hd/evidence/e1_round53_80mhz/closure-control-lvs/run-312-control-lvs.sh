#!/usr/bin/env bash
set -euo pipefail
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
src=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
p=$root/physical/soc_sky130hd
lvs=$p/sram_lvs
e=$p/evidence/e1_round53_80mhz
control=$e/closure-filled-control
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
tech=$flow/platforms/sky130hd
img=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
out=$e/closure-control-lvs
mkdir "$out"
test -s "$control/port-label-metal.json"
cp "$src"/{normalize-312-tie-lvs.py,run-312-control-lvs.sh} "$out/"
sha256sum "$control"/6_final.{gds,odb} "$tech/lvs/sky130hd.lylvs" "$tech/cdl/sky130hd.cdl" > "$out/inputs.sha256"
python3 "$lvs/extract_boundaries.py" "$tech/lvs/sky130hd.lylvs" "$out/boundaries.lylvs"
common=(docker run --rm --pull=never --network none -v "$root:/project:ro" -v "$control:/candidate:ro" -v "$out:/out")
"${common[@]}" --cpus=1 --memory=1750m -e ODB=/candidate/6_final.odb -e OUT=/out/raw-intended.tsv --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$img" -threads 1 -no_init -exit /project/physical/soc_sky130hd/sram_lvs/dump_odb_pins.tcl > "$out/expected.log" 2>&1
"${common[@]}" --cpus=2 --memory=2800m -e QT_QPA_PLATFORM=offscreen --entrypoint bash "$img" /project/physical/soc_sky130hd/sram_lvs/measure-klayout.sh -b -r /out/boundaries.lylvs -rd gds=/candidate/6_final.gds -rd out=/out/raw-physical.tsv > "$out/extraction.log" 2>&1
python3 "$out/normalize-312-tie-lvs.py" "$out/raw-intended.tsv" "$out/raw-physical.tsv" "$tech/cdl/sky130hd.cdl" "$out" > "$out/normalize.log" 2>&1
python3 "$lvs/compare_boundaries.py" "$out" > "$out/compare.log" 2>&1
