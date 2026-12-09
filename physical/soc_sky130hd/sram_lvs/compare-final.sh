#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
w="$cache/jobs/mask-flat"
t="$cache/pdk/sky130A/libs.tech/netgen/sky130A_setup.tcl"
export PATH="$cache/binroot/bin:$PATH"
cd "$w"
python3 "$here/expand_fingers.py" reference-physical.spice "$here/upstream-senseamp.spice" reference-final.spice reference-wrong-width.spice "$here/results/fingers-audit.json"
for test in final wrong-width; do
  netgen -batch lvs "layout.spice physical_macro_flat" "reference-$test.spice sram22_256x32m4w8" "$t" "$test.log" -json > "$here/results/$test-netgen.log" 2>&1
  gzip -c "$test.log" > "$here/results/$test-comparison.log.gz"
  gzip -c "$test.json" > "$here/results/$test-comparison.json.gz"
  tail -12 "$test.log"
done
