#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
soc=$(dirname "$here"); root=$(cd "$soc/../.." && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
export PDK_ROOT="$cache/pdk" PATH="$cache/binroot/bin:$PATH"
export TOP=sram22_256x32m4w8 FLAT=physical_macro_flat
work="$cache/jobs/mask-flat"; mkdir -p "$work" "$here/results"
cd "$work"
if [[ ! -s mask-flat.gds ]]; then
  docker run --rm --network none --pull=never --cpus=2 --memory=3g --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$work:/out" -e QT_QPA_PLATFORM=offscreen --entrypoint klayout morphcore-orfs-agent:local -b -r /project/physical/soc_sky130hd/sram_lvs/mask_flat.py -rd input_gds="/project/experiments/sram22_1k_finish/macro/$TOP.gds" -rd output_gds=/out/mask-flat.gds > "$here/results/mask-flat-input.log" 2>&1
fi
export GDS="$work/mask-flat.gds" OUTSPICE="$work/layout.spice"
python3 "$here/reference.py" "$soc/reference/$TOP.spice" "$work/reference-modern.spice"
magic -dnull -noconsole -rcfile "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc" "$here/extract_flat.tcl" > "$here/results/mask-flat-extract.log" 2>&1
test -s "$OUTSPICE"
netgen -batch lvs "$OUTSPICE $FLAT" "$work/reference-modern.spice $TOP" "$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl" "$work/comparison.log" -json > "$here/results/mask-flat-netgen.log" 2>&1
tail -n 35 "$here/results/mask-flat-netgen.log"
gzip -c comparison.log > "$here/results/mask-flat-comparison.log.gz"
gzip -c comparison.json > "$here/results/mask-flat-comparison.json.gz"
