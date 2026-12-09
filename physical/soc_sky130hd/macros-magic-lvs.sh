#!/usr/bin/env bash
# A full hierarchical comparison, with the SRAM polygons read as one physical master.
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd); root=$(cd "$p/../.." && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
v=${FLOW_VARIANT:-tt_10ns}
case "${1:-soc}" in
  probe) top=sram22_probe; n=1; base="$root/experiments/sram22_1k_finish/artifacts_rstb_local";;
  soc) top=morphcore_soc; n=13; base="$p/artifacts";;
  *) exit 2;;
esac
[[ "$v" =~ ^[a-zA-Z0-9_-]+$ ]]
w="$cache/jobs/$top-$v"; mkdir -p "$w"
e="$p/evidence/$v/magic-$top"; mkdir -p "$e"
r="/data/results/sky130hd/$top/$v/6_final"
raw="$base/results/sky130hd/$top/$v/6_final.gds"
test -s "$raw"; m="$cache/jobs/mask-flat"; test -s "$m/reference-final.spice"
export PDK_ROOT="$cache/pdk" PATH="$cache/binroot/bin:$PATH"
std="$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"
t="$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl"
sha256sum "$raw" "$std" "$m/reference-final.spice" "$m/mask-flat.gds" > "$e/inputs.sha256"
d=(docker run --rm --network none --pull=never --cpus=2 --memory=2500m --user "$(id -u):$(id -g)" -v "$p:/phys:ro" -v "$base:/data:ro" -v "$w:/work" -v "$std:/reference/hd.spice:ro" -v "$m:/sram:ro")
"${d[@]}" -e QT_QPA_PLATFORM=offscreen --entrypoint klayout morphcore-orfs-agent:local -b -r /phys/soc_lvs_flat_macro.py -rd input_gds="$r.gds" -rd flat_gds=/sram/mask-flat.gds -rd top_name="$top" -rd count="$n" -rd output_gds=/work/flat-macro.gds > "$e/mask-flatten.log" 2>&1
"${d[@]}" -i -e R="$r" -w /work --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad morphcore-orfs-agent:local -threads 1 -no_init -exit /dev/stdin <<'TCL' > "$e/write-cdl.log" 2>&1
read_db $::env(R).odb
write_cdl -masters [list /reference/hd.spice /sram/reference-final.spice] /work/top.cdl
TCL
cd "$w"
# Keep master declarations in the exact order given to write_cdl.
cat top.cdl "$std" "$m/reference-final.spice" > schematic.spice
export TOP="$top" GDS="$w/flat-macro.gds" OUTSPICE="$w/extracted.spice"
magic -dnull -noconsole -rcfile "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc" "$p/sram_lvs/extract.tcl" > "$e/magic.log" 2>&1
test -s extracted.spice
netgen -batch lvs "$w/extracted.spice $top" "$w/schematic.spice $top" "$t" "$w/compare.log" -json > "$e/netgen.log" 2>&1
gzip -c compare.log > "$e/compare.log.gz"
gzip -c compare.json > "$e/compare.json.gz"
tail -12 compare.log
grep -F 'Circuits match uniquely.' compare.log | tail -1
if grep -Eiq 'Property errors were found|Netlists do not match|Netlists do not compare' compare.log; then exit 1; fi
