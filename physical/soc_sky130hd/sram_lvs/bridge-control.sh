#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/design.sh"
memory_mb=${LVS_GEOMETRY_MEMORY_MB:-2500}
[[ "$memory_mb" =~ ^[1-9][0-9]*$ ]]
out="$here/results/$top-$v"
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
w="$cache/jobs/physical-fault-$top-$v"
mkdir -p "$w"
g="/project/$base/results/sky130hd/$top/$v/6_final.gds"
test -s "$out/boundaries.lylvs"
d=(docker run --rm --pull=never --network none --memory "${memory_mb}m" --memory-swap "${memory_mb}m" --cpus=2 -e QT_QPA_PLATFORM=offscreen --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$out:/out" -v "$w:/work" --entrypoint bash morphcore-orfs-agent:local /project/physical/soc_sky130hd/sram_lvs/measure-klayout.sh -b)
"${d[@]}" -r /project/physical/soc_sky130hd/sram_lvs/bridge_control.py -rd original="$g" -rd fault_gds=/work/bridged.gds -rd oracle=/out/intended-pins.tsv -rd report=/out/bridge-geometry.json > "$out/bridge.log" 2>&1
"${d[@]}" -r /out/boundaries.lylvs -rd gds=/work/bridged.gds -rd out=/out/bridge-pins.tsv >> "$out/bridge.log" 2>&1
python3 "$here/compare_boundaries.py" "$out" --physical "$out/bridge-pins.tsv" --out bridge-net-partition.json --expect-physical-short
python3 - "$out/bridge-net-partition.json" <<'PY'
import json,sys
r=json.load(open(sys.argv[1]))
assert r["shorts"], "Geometry bridge did not produce a detected electrical short"
print("Physical bridge detected",r["shorts"])
PY

