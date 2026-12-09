#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/design.sh"
memory_mb=${LVS_GEOMETRY_MEMORY_MB:-2500}
[[ "$memory_mb" =~ ^[1-9][0-9]*$ ]]
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
out="$here/results/$top-$v"
mkdir -p "$out"
g="$base/results/sky130hd/$top/$v/6_final.gds"
deck="$flow/platforms/sky130hd/lvs/sky130hd.lylvs"
sha256sum "$deck" "$root/$g" > "$out/geometry-extract-inputs.sha256"
python3 "$here/extract_boundaries.py" "$deck" "$out/boundaries.lylvs"
docker run --rm --pull=never --network none --memory "${memory_mb}m" --memory-swap "${memory_mb}m" --cpus=2 -e QT_QPA_PLATFORM=offscreen --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$out:/out" --entrypoint bash morphcore-orfs-agent:local /project/physical/soc_sky130hd/sram_lvs/measure-klayout.sh -b -r /out/boundaries.lylvs -rd gds="/project/$g" -rd out=/out/physical-pins.tsv > "$out/geometry-extract.log" 2>&1

