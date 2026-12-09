#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/design.sh"
g="$base/results/sky130hd/$top/$v/6_final.gds"
master=experiments/sram22_1k_finish/macro/sram22_256x32m4w8.gds
cd "$root"
test -s "$g"
out="$here/results/$top-$v"
mkdir -p "$out"
sha256sum "$master" "$g" > "$out/embedded-inputs.sha256"
docker run --rm --pull=never --network none --memory 1900m --cpus=1 -e QT_QPA_PLATFORM=offscreen --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$out:/out" --entrypoint klayout morphcore-orfs-agent:local -b -r /project/physical/soc_sky130hd/sram_lvs/check_embedded.py -rd macro_gds="/project/$master" -rd chip_gds="/project/$g" -rd top_name="$top" -rd count="$count" -rd output=/out/embedded-master.json

