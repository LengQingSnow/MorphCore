#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
physical=$(dirname "$here")
root=$(cd "$physical/../.." && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
export PATH="$cache/binroot/bin:$PATH"
export PDKPATH=$(dirname "$(dirname "$(dirname "$(find "$cache/pdk" -type f -name sky130A.tech -print -quit)")")")
export PDK_ROOT=$(dirname "$PDKPATH")
t="$PDKPATH/libs.tech"
mode=${1:-macro}
case $mode in
  macro) export TOP=sram22_256x32m4w8; export GDS="$root/experiments/sram22_1k_finish/macro/$TOP.gds"; reference="$physical/reference/$TOP.spice";;
  *) echo "Expected macro"; exit 2;;
esac
work="$cache/jobs/$mode"
mkdir -p "$work" "$here/results"
export OUTSPICE="$work/layout.spice"
cd "$work"
sha256sum "$GDS" "$reference" "$t"/{magic/sky130A.tech,netgen/sky130A_setup.tcl} > "$here/results/$mode-inputs.sha256"
magic -dnull -noconsole -rcfile "$t/magic/sky130A.magicrc" "$here/extract.tcl" > "$here/results/$mode-extract.log" 2>&1
test -s "$OUTSPICE"
netgen -batch lvs "$OUTSPICE $TOP" "$reference $TOP" "$t/netgen/sky130A_setup.tcl" "$work/comparison.log" -json > "$work/netgen.log" 2>&1
tail -n 100 "$work/comparison.log" > "$here/results/$mode-compare-tail.log"
tail -n 20 "$work/netgen.log"
