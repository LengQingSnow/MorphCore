#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/design.sh"
out="$here/results/$top-$v/hd-leaves"
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
w="$cache/jobs/hd-$top-$v"
mkdir -p "$w" "$out"
g="$base/results/sky130hd/$top/$v/6_final.gds"
export PDK_ROOT="$cache/pdk" PATH="$cache/binroot/bin:$PATH"
std="$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"
setup="$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl"
sha256sum "$root/$g" "$std" "$setup" > "$out/inputs.sha256"
docker run --rm --pull=never --network none --memory 1600m --cpus=1 -e QT_QPA_PLATFORM=offscreen --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$w:/work" -v "$out:/out" --entrypoint klayout morphcore-orfs-agent:local -b -r /project/physical/soc_sky130hd/sram_lvs/collect_hd.py -rd gds="/project/$g" -rd output_gds=/work/hd.gds -rd masters=/work/masters.list -rd pin_shapes=/out/spacer-pins.json
cd "$w"
HD_GDS="$w/hd.gds" HD_MASTERS="$w/masters.list" magic -dnull -noconsole -rcfile "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc" "$here/leaf_magic.tcl" > "$out/magic.log" 2>&1
python3 "$here/leaf-netgen.py" "$std" "$setup" "$out" | tee "$out/netgen.log"

