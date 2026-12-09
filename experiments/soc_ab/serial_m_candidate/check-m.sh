#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
scratch="$cache/soc-timing/serial_m/ex-check"
mkdir -p "$scratch" "$here/m-results"
python3 "$here/vectors.py" "$scratch/vectors.txt"
for mode in 2 1; do
 docker run --rm --network none --cpus=1 --memory=750m --user "$(id -u):$(id -g)" -v "$scratch:/build" \
   -v "$here:/test:ro" -w /build morphcore-ibex:3.8.1 bash -ec '
   verilator --binary --timing --build -j 1 -Wno-fatal --top-module ex_check -GSelection="$1" --Mdir "obj_$1" /test/ex-check.sv /test/generated/morphcore_soc.v >"compile-$1.log" 2>&1 || { tail -30 "compile-$1.log"; exit 1; }
   ./obj_"$1"/Vex_check' bash "$mode" | tee "$here/m-results/$mode.log"
done
