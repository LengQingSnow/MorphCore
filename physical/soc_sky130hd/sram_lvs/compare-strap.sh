#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
w="$cache/jobs/mask-flat"
t="$cache/pdk/sky130A/libs.tech/netgen/sky130A_setup.tcl"
export PATH="$cache/binroot/bin:$PATH"
cd "$w"
python3 "$here/strap_reference.py" reference-modern.spice layout.spice reference-physical.spice reference-shorted.spice "$here/results/strap-audit.json"
for test in physical shorted; do
  netgen -batch lvs "layout.spice physical_macro_flat" "reference-$test.spice sram22_256x32m4w8" "$t" "$test.log" -json > "$here/results/$test-netgen.log" 2>&1
  gzip -c "$test.log" > "$here/results/$test-comparison.log.gz"
  gzip -c "$test.json" > "$here/results/$test-comparison.json.gz"
  tail -9 "$test.log"
done
