#!/usr/bin/env bash
set -euo pipefail
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
src=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
p=$root/physical/soc_sky130hd
e=$p/evidence/e1_round53_80mhz
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
tech=/orfs-flow/flow/platforms/sky130hd
macro=/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
baseline=$p/artifacts/results/sky130hd/morphcore_soc/e1_round53_80mhz
out=$e/closure-filled-control
img=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
mkdir "$out"
cp "$src/closure-port-pdn-control.def" "$out/port-patched.def"
cp "$src"/{run-312-filled-control.sh,closure-fill-audit.tcl,closure-port-metal.py,closure-port-changes.json,probe-312-ports.py} "$out/"
cp "$e/closure-pdn-final/klayout.lyt" "$out/"
cp "$baseline/6_final.sdc" "$out/clock.sdc"
cp "$baseline/6_final.sdc" "$out/6_final.sdc"
common=(docker run --rm --pull=never --network none --cpus=2
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$out:/verify")
k=("${common[@]}" --memory=3200m -e QT_QPA_PLATFORM=offscreen --entrypoint klayout "$img")
"${common[@]}" --memory=2700m --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$img" -no_init -threads 2 -exit /verify/closure-fill-audit.tcl > "$out/audit.log" 2>&1
"${k[@]}" -zz -rd design_name=morphcore_soc -rd in_def=/verify/6_final.def -rd in_files="$tech/gds/sky130_fd_sc_hd.gds $macro.gds" -rd seal_file= -rd out_file=/verify/6_final.gds -rd tech_file=/verify/klayout.lyt -rd layer_map= -r /orfs-flow/flow/util/def2stream.py > "$out/stream.log" 2>&1
"${k[@]}" -b -r /verify/probe-312-ports.py -rd input_gds=/verify/6_final.gds -rd output_json=/verify/port-label-metal.json > "$out/port-label-metal.log" 2>&1
printf 'CONTROL_STREAM_AND_AUDIT_DONE\n'
"${k[@]}" -b -r /morphcore/physical/soc_sky130hd/reference/sky130A_mr.drc -rd input=/verify/6_final.gds -rd top_cell=morphcore_soc -rd report=/verify/full-mpw.lyrdb -rd feol=true -rd beol=true -rd offgrid=true -rd seal=false -rd floating_met=false -rd sram_exclude=false > "$out/full-mpw.log" 2>&1
python3 - "$out/full-mpw.lyrdb" "$out/full-drc.json" <<'PY'
from collections import Counter
from pathlib import Path
import json, sys
from xml.etree.ElementTree import parse
source, out=map(Path,sys.argv[1:])
root=parse(source)
assert root.findtext("top-cell")=="morphcore_soc"
rules=Counter(m.findtext("category").strip("'") for m in root.findall("items/item"))
out.write_text(json.dumps({"total":sum(rules.values()),"rules":dict(rules)},indent=2)+"\n")
print(dict(rules),flush=True)
PY
