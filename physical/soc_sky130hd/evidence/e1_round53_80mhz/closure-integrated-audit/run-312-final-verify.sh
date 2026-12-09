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
route=$e/closure-integrated-route
out=$e/closure-integrated-audit
img=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
mkdir "$out"
cp "$src"/{run-312-final-verify.sh,closure-export-routed.tcl,closure-fill-audit.tcl,closure-port-metal.py,probe-312-ports.py,normalize-312-tie-lvs.py} "$out/"
cp "$e/closure-pdn-final/klayout.lyt" "$out/"
cp "$baseline/6_final.sdc" "$out/clock.sdc"
cp "$baseline/6_final.sdc" "$out/6_final.sdc"
echo 'Waiting for the integrated detailed-route checkpoint' | tee "$out/stage.txt"
until grep -q '^CLOSURE_DRT_FINISH$' "$route/detail.log"; do
  if ! docker inspect morphcore-312-integrated-drt >/dev/null 2>&1; then
    if grep -q '^CLOSURE_DRT_FINISH$' "$route/detail.log"; then break; fi
    echo 'The integrated detail-route process stopped before writing a verified route. See detail.log.' | tee "$out/stage.txt"
    exit 3
  fi
  sleep 20
done
grep -E '^CLOSURE_DRT_RESULT' "$route/detail.log" | tee "$out/router-result.txt"
common=(docker run --rm --pull=never --network none --cpus=2 -v "$root:/morphcore:ro" -v "$root:/project:ro"
  -v "$flow:/orfs-flow/flow:ro" -v "$out:/verify" -v "$out:/out" -v "$route:/route:ro")
ord=("${common[@]}" --memory=2700m --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$img" -no_init -threads 2 -exit)
k=("${common[@]}" --memory=3800m -e QT_QPA_PLATFORM=offscreen --entrypoint klayout "$img")
"${ord[@]}" /verify/closure-export-routed.tcl > "$out/export-routed.log" 2>&1
python3 "$out/closure-port-metal.py" "$out/routed.def" "$out/port-patched.def" "$out/port-changes.json"
echo 'Filling the integrated candidate and extracting its parasitics' | tee "$out/stage.txt"
"${ord[@]}" /verify/closure-fill-audit.tcl > "$out/audit.log" 2>&1
"${k[@]}" -zz -rd design_name=morphcore_soc -rd in_def=/verify/6_final.def -rd in_files="$tech/gds/sky130_fd_sc_hd.gds $macro.gds" -rd seal_file= -rd out_file=/verify/6_final.gds -rd tech_file=/verify/klayout.lyt -rd layer_map= -r /orfs-flow/flow/util/def2stream.py > "$out/stream.log" 2>&1
"${k[@]}" -b -r /verify/probe-312-ports.py -rd input_gds=/verify/6_final.gds -rd output_json=/verify/port-label-metal.json > "$out/port-label-metal.log" 2>&1
sha256sum "$out"/6_final.{odb,def,gds,sdc,spef,v} > "$out/final-files.sha256"
echo 'Checking logic equivalence and running independent physical verification' | tee "$out/stage.txt"
(
  args=(--rm --pull=never --network none --memory=2g --cpus=2 --entrypoint python3
    -e LEC_CELL_MODEL=liberty -e PATH=/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin
    -v "$p/routed-cec.py:/cec.py:ro" -v "$p/aig-cec.py:/aig-cec.py:ro" -v "$flow:/flow:ro"
    -v "$baseline/1_synth.v:/synth.v:ro" -v "$root/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v:/macro.v:ro"
    -v "$out:/out" -w /out)
  docker run "${args[@]}" "$img" /cec.py /synth.v /out/6_final.v morphcore_soc 13 > "$out/cec.log" 2>&1
) & cec=$!
"${k[@]}" -b -r /morphcore/physical/soc_sky130hd/reference/sky130A_mr.drc -rd input=/verify/6_final.gds -rd top_cell=morphcore_soc -rd report=/verify/full-mpw.lyrdb -rd feol=true -rd beol=true -rd offgrid=true -rd seal=false -rd floating_met=false -rd sram_exclude=false > "$out/full-mpw.log" 2>&1
python3 - "$out/full-mpw.lyrdb" "$out/full-drc.json" <<'PY'
from collections import Counter
from pathlib import Path
from xml.etree.ElementTree import parse
import json,sys
x,y=map(Path,sys.argv[1:])
r=parse(x)
assert r.findtext("top-cell")=="morphcore_soc"
n=Counter(e.findtext("category").strip("'") for e in r.findall("items/item"))
y.write_text(json.dumps({"total":sum(n.values()),"rules":dict(n)},indent=2)+"\n")
print(dict(n),flush=True)
PY
if wait "$cec"; then echo 'CEC exit 0' > "$out/cec.status"; else echo 'CEC did not pass; inspect cec.log' > "$out/cec.status"; fi
echo 'Extracting independent GDS connectivity for hierarchical LVS' | tee "$out/stage.txt"
python3 "$p/sram_lvs/extract_boundaries.py" "$flow/platforms/sky130hd/lvs/sky130hd.lylvs" "$out/boundaries.lylvs"
docker run --rm --pull=never --network none --cpus=1 --memory=1800m -v "$root:/project:ro" -v "$out:/out" -e ODB=/out/6_final.odb -e OUT=/out/raw-intended.tsv --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$img" -threads 1 -no_init -exit /project/physical/soc_sky130hd/sram_lvs/dump_odb_pins.tcl > "$out/lvs-intended.log" 2>&1
docker run --rm --pull=never --network none --cpus=2 --memory=3200m -e QT_QPA_PLATFORM=offscreen -v "$root:/project:ro" -v "$out:/out" --entrypoint bash "$img" /project/physical/soc_sky130hd/sram_lvs/measure-klayout.sh -b -r /out/boundaries.lylvs -rd gds=/out/6_final.gds -rd out=/out/raw-physical.tsv > "$out/lvs-extraction.log" 2>&1
python3 "$out/normalize-312-tie-lvs.py" "$out/raw-intended.tsv" "$out/raw-physical.tsv" "$flow/platforms/sky130hd/cdl/sky130hd.cdl" "$out" > "$out/lvs-normalize.log" 2>&1
python3 "$p/sram_lvs/compare_boundaries.py" "$out" > "$out/lvs-compare.log" 2>&1
echo 'Integrated verification reports written; evaluate all result files before release' | tee "$out/stage.txt"
