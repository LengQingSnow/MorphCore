#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
soc=$(dirname "$here"); root=$(cd "$soc/../.." && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
export PDK_ROOT="$cache/pdk" PATH="$cache/binroot/bin:$PATH"
export TOP=sram22_256x32m4w8 FLAT=physical_macro_flat
export GDS="$root/experiments/sram22_1k_finish/macro/$TOP.gds"
work="$cache/jobs/flat"; mkdir -p "$work" "$here/results"
export OUTSPICE="$work/layout.spice"
cd "$work"
python3 "$here/reference.py" "$soc/reference/$TOP.spice" "$work/reference-modern.spice" > "$here/results/model-alias.log"
if [[ ${1:-extract} != compare ]]; then
  magic -dnull -noconsole -rcfile "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc" "$here/extract_flat.tcl" > "$here/results/flat-extract.log" 2>&1
fi
test -s "$OUTSPICE"
netgen -batch lvs "$OUTSPICE $FLAT" "$work/reference-modern.spice $TOP" "$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl" "$work/comparison.log" -json > "$work/netgen.log" 2>&1
tail -n 100 "$work/comparison.log" > "$here/results/flat-compare-tail.log"
tail -n 20 "$work/netgen.log"
