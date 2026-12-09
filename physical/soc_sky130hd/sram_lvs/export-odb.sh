#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/design.sh"
out="$here/results/$top-$v"
mkdir -p "$out"
r="$base/results/sky130hd/$top/$v/6_final.odb"
sha256sum "$root/$r" > "$out/intended-odb.sha256"
docker run --rm --network none --pull=never --cpus=1 --memory=1600m --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$out:/out" -e ODB="/project/$r" -e OUT=/out/intended-pins.tsv --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad morphcore-orfs-agent:local -threads 1 -no_init -exit /project/physical/soc_sky130hd/sram_lvs/dump_odb_pins.tcl

