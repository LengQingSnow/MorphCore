#!/usr/bin/env bash
set -euo pipefail
r=/job/klvs/recipe
for cell in openframe_project_wrapper morphcore_soc; do
  export ODB=/job/package/odb/$cell.odb OUT=/tmp/$cell.expected
  sha256sum "$ODB" "/job/package/verilog/gl/$cell.v" >> input.sha256
  openroad -no_init -threads 1 -exit "$r/export.tcl" > "$cell.log" 2>&1 || { tail -20 "$cell.log";exit 1; }
  head -1 "$OUT"
  gzip -c -n -1 "$OUT" > "$cell.expected.gz"
done
sha256sum -c input.sha256
sha256sum *.expected.gz > output.sha256
