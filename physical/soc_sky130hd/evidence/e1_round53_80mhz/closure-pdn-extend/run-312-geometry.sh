#!/usr/bin/env bash
set -euo pipefail
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
src=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
p=$root/physical/soc_sky130hd
e=$p/evidence/e1_round53_80mhz
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
tech=/orfs-flow/flow/platforms/sky130hd
macro=/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
img=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
variant=${1:?variant}
out=$e/$variant
build=$src/$variant
ref=$e/south-sram-five-trial
mkdir "$out"
cp "$build"/{soc-pdn.def,batch-pdn.json} "$out/"
cp "$ref"/{verify-soc-pdn.tcl,klayout.lyt,upper-preview.drc} "$out/"
cp "$src"/{closure-batch-pdn.py,run-312-geometry.sh} "$out/"
common=(docker run --rm --pull=never --network none -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$out:/trial")
k=("${common[@]}" --cpus=2 --memory=2600m -e QT_QPA_PLATFORM=offscreen --entrypoint klayout "$img")
(
 "${common[@]}" --cpus=2 --memory=2700m --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$img" \
 -no_init -threads 2 -exit /trial/verify-soc-pdn.tcl > "$out/power.log" 2>&1
) & power=$!
"${k[@]}" -zz -rd design_name=morphcore_soc -rd in_def=/trial/soc-pdn.def \
  -rd in_files="$tech/gds/sky130_fd_sc_hd.gds $macro.gds" -rd seal_file= \
  -rd out_file=/trial/soc-pdn.gds -rd tech_file=/trial/klayout.lyt -rd layer_map= \
  -r /orfs-flow/flow/util/def2stream.py > "$out/stream.log" 2>&1
"${k[@]}" -b -r /trial/upper-preview.drc -rd input=/trial/soc-pdn.gds -rd top_cell=morphcore_soc \
  -rd report=/trial/upper-metals.lyrdb -rd feol=false -rd beol=true -rd offgrid=false -rd seal=false \
  -rd floating_met=false -rd sram_exclude=false > "$out/upper-metals.log" 2>&1
python3 - "$out/upper-metals.lyrdb" "$out/upper-summary.json" <<'PY'
from collections import Counter
from pathlib import Path
from xml.etree.ElementTree import parse
import json,sys
p,r=map(Path,sys.argv[1:])
root=parse(p)
assert root.findtext("top-cell")=="morphcore_soc"
rules={x.findtext("name") for x in root.findall("categories/category")}
assert {"m4.2","via4.2","m5.2"}<=rules
data=Counter(x.findtext("category").strip("'") for x in root.findall("items/item"))
r.write_text(json.dumps(dict(total=sum(data.values()),rules=dict(data)),indent=2)+"\n")
print(data,flush=True)
PY
wait "$power"
grep -E '^(SRAM_RAIL_RESULT|SIGNAL_CONNECTIVITY|POWER_RESULT)' "$out/power.log"
(cd "$ref" && tr -d '\r' < candidate.sha256 | sha256sum -c -) > "$out/parent-verified.log"
(cd "$out" && sha256sum soc-pdn.{def,odb,gds} upper-metals.lyrdb > candidate.sha256)
