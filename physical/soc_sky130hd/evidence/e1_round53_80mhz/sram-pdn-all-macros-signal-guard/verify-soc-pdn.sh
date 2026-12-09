#!/usr/bin/env bash
set -euo pipefail

root=/mnt/e/Workspace/OpenROAD/2_MorphCore
physical=$root/physical/soc_sky130hd
evidence=$physical/evidence/e1_round53_80mhz
scratch=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
flows=/home/openroad/.local/share/morphcore/orfs_flow/flow
base=$physical/artifacts/results/sky130hd/morphcore_soc/e1_round53_80mhz
archive=$physical/evidence/E1-round53-DRC0-20261205/round-53.odb
variant=${1:-initial}
if [[ $variant == signal-guard ]]; then
  out=$evidence/sram-pdn-all-macros-signal-guard
  build=$scratch/soc-pdn-signal-guard
else
  out=$evidence/sram-pdn-all-macros
  build=$scratch/soc-pdn-expansion-final
fi
macro=/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
deck=/morphcore/physical/soc_sky130hd/reference/sky130A_mr.drc
platform=/orfs-flow/flow/platforms/sky130hd
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9

expected=0c9f87673da0222a0c21506dac493244d022f0ff3174b512e3c771330b5586ee
printf '%s  %s\n' "$expected" "$archive" "$expected" "$base/6_final.odb" | sha256sum -c -
docker image inspect "$image" --format '{{.Id}}'
mkdir -p "$out"
cp "$evidence/klayout.lyt" "$out/"
cp "$scratch"/{expand-sram-pdn.py,verify-soc-pdn.tcl,verify-soc-pdn-gds.py,summarize-soc-pdn-drc.py,verify-soc-pdn.sh} "$out/"
cp "$build"/{soc-pdn.def,geometry.json} "$out/"
if [[ $variant == signal-guard ]]; then
  cp "$scratch"/{collect-soc-signal-geometry.py,soc-signal-obstacles.json} "$out/"
fi
sha256sum "$archive" "$base"/6_final.{odb,def,gds,sdc} > "$out/baseline.sha256"
python3 - "$base/6_final.def" "$out/soc-pdn.def" <<'PY' | tee "$out/preserved-def.log"
import hashlib
import sys

def parts(path):
    structural, special, last = [hashlib.sha256() for _ in range(3)]
    target = structural
    with open(path, "rb") as inp:
        for data in inp:
            line = data.rstrip(b"\r\n") + b"\n"
            if line.startswith(b"SPECIALNETS "):
                target = special
            target.update(line)
            if line == b"END SPECIALNETS\n":
                target = last
    return [h.hexdigest() for h in (structural, special, last)]

old, new = map(parts, sys.argv[1:])
assert old[0] == new[0] and old[2] == new[2] and old[1] != new[1]
print("All DEF sections outside SPECIALNETS (including placement and signal routes) match.")
print(f"Original SPECIALNETS {old[1]}")
print(f"Updated  SPECIALNETS {new[1]}")
PY

common=(docker run --rm --pull=never --network none
  -v "$root:/morphcore:ro" -v "$flows:/orfs-flow/flow:ro" -v "$out:/trial")
k=("${common[@]}" --cpus=2 --memory=4600m -e QT_QPA_PLATFORM=offscreen --entrypoint klayout "$image")
(
  "${common[@]}" --cpus=2 --memory=2700m --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$image" \
    -no_init -threads 2 -exit /trial/verify-soc-pdn.tcl > "$out/power.log" 2>&1
) & check_pid=$!

"${k[@]}" -zz -rd design_name=morphcore_soc -rd in_def=/trial/soc-pdn.def \
  -rd in_files="$platform/gds/sky130_fd_sc_hd.gds $macro.gds" -rd seal_file= \
  -rd out_file=/trial/soc-pdn.gds -rd tech_file=/trial/klayout.lyt -rd layer_map= \
  -r /orfs-flow/flow/util/def2stream.py > "$out/stream.log" 2>&1
echo "Whole-chip GDS written"
if ! wait "$check_pid"; then tail -20 "$out/power.log"; fi
grep -E '^(SRAM_RAIL_RESULT|SIGNAL_CONNECTIVITY|POWER_RESULT)' "$out/power.log" || true

(
  "${k[@]}" -b -r /trial/verify-soc-pdn-gds.py -rd input_gds=/trial/soc-pdn.gds \
    -rd geometry_json=/trial/geometry.json -rd result_json=/trial/via4-gds.json > "$out/via4-gds.log" 2>&1
) & via_pid=$!

if [[ $variant == signal-guard ]]; then
  while [[ ! -s "$evidence/sram-pdn-all-macros/drc-comparison.json" ]]; do
    if ! docker ps --format '{{.Command}}' | grep -q 'klayout'; then break; fi
    sleep 8
  done
fi

"${k[@]}" -b -r "$deck" -rd input=/trial/soc-pdn.gds -rd top_cell=morphcore_soc \
  -rd report=/trial/mpw-beol.lyrdb -rd feol=false -rd beol=true -rd offgrid=true -rd seal=false \
  -rd floating_met=false -rd sram_exclude=false > "$out/drc.log" 2>&1
wait "$via_pid" || tail -20 "$out/via4-gds.log"
python3 "$out/summarize-soc-pdn-drc.py" "$evidence/soc-mpw.lyrdb" "$out/mpw-beol.lyrdb" \
  "$out/geometry.json" "$out/drc-comparison.json"
sha256sum -c "$out/baseline.sha256"
