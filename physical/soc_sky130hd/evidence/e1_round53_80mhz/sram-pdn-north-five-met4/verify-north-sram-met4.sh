#!/usr/bin/env bash
set -euo pipefail

root=/mnt/e/Workspace/OpenROAD/2_MorphCore
src=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
p=$root/physical/soc_sky130hd
evidence=$p/evidence/e1_round53_80mhz
base=$evidence/sram-pdn-all-macros-signal-guard
pilot=$evidence/sram-pdn-north-bank6-met4
if [[ ${1:-pilot} == all ]]; then
  out=$evidence/sram-pdn-north-five-met4
  build=$src/sram-north-five-met4-narrow
  expected=505
else
  out=$pilot
  build=$src/sram-north-bank6-met4-narrow
  expected=101
fi
stashed=$p/evidence/E1-round53-DRC0-20261205/round-53.odb
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
tech=/orfs-flow/flow/platforms/sky130hd
macro=/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
img=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9

docker image inspect "$img" --format '{{.Id}}'
mkdir "$out"
cp "$base"/{geometry.json,klayout.lyt,upper-preview.drc,verify-soc-pdn.tcl,verify-soc-pdn-stack-gds.py} "$out/"
cp "$build"/{soc-pdn.def,patch-changes.json} "$out/"
cp "$src"/{narrow-north-sram-met4.py,compare-north-sram-upper-drc.py,verify-north-sram-met4.sh,audit-north-sram-met4-gds.py} "$out/"
python3 - "$base/soc-pdn.def" "$out/soc-pdn.def" "$out/patch-changes.json" "$expected" "$pilot/patch-changes.json" <<'PY' | tee "$out/def-diff.log"
from itertools import zip_longest
from pathlib import Path
import json,sys
base,final,changes,number,pilot=map(Path,sys.argv[1:])
rows={e["def_line"]:e for e in json.loads(changes.read_text())["changes"]}
expected=int(number.name)
if expected>101:
    pilot_rows={e["def_line"]:e for e in json.loads(pilot.read_text())["changes"]}
    assert len(pilot_rows)==101 and all(rows.get(k)==v for k,v in pilot_rows.items())
    print("The 101 bank-6 edits match the verified pilot exactly.")
found=0
with base.open() as before, final.open() as after:
    for no,(a,b) in enumerate(zip_longest(before,after),1):
        assert a is not None and b is not None
        if a==b:
            assert no not in rows
        else:
            row=rows[no]
            assert (a.strip(),b.strip())==(row["before"],row["after"])
            assert a.replace("met4 1180 + SHAPE DRCFILL","met4 400 + SHAPE DRCFILL",1)==b
            found+=1
assert found==len(rows)==expected
print(f"Verified {found} north-bank VSS met4 patch widths changed. All other DEF records match.")
PY

common=(docker run --rm --pull=never --network none
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$out:/trial")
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
python3 "$out/compare-north-sram-upper-drc.py" "$base/upper-preview.lyrdb" "$out/upper-metals.lyrdb" \
  "$out/upper-drc-comparison.json" "$out/patch-changes.json"

"${k[@]}" -b -r /trial/verify-soc-pdn-stack-gds.py -rd input_gds=/trial/soc-pdn.gds \
  -rd geometry_json=/trial/geometry.json -rd result_json=/trial/stack-gds.json > "$out/stack-gds.log" 2>&1
cat "$out/stack-gds.log"
"${k[@]}" -b -r /trial/audit-north-sram-met4-gds.py \
  -rd reference_gds=/morphcore/physical/soc_sky130hd/evidence/e1_round53_80mhz/sram-pdn-all-macros-signal-guard/soc-pdn.gds \
  -rd candidate_gds=/trial/soc-pdn.gds -rd patch_json=/trial/patch-changes.json \
  -rd output_json=/trial/met4-gds-diff.json > "$out/met4-gds-diff.log" 2>&1
cat "$out/met4-gds-diff.log"
wait "$power"
grep -E '^(SRAM_RAIL_RESULT|SIGNAL_CONNECTIVITY|POWER_RESULT)' "$out/power.log"
grep -qx 'POWER_RESULT VDD code=0 value=1' "$out/power.log"
grep -qx 'POWER_RESULT VSS code=0 value=1' "$out/power.log"
grep -qx 'SIGNAL_CONNECTIVITY 1' "$out/power.log"
(cd "$base" && tr -d '\r' < candidate.sha256 | sha256sum -c -) | tee "$out/parent-verified.log"
printf '%s  %s\n' 0c9f87673da0222a0c21506dac493244d022f0ff3174b512e3c771330b5586ee "$stashed" | sha256sum -c - | tee "$out/round53-verified.log"
(cd "$out" && sha256sum soc-pdn.{def,odb,gds} upper-metals.lyrdb > candidate.sha256)
