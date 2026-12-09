#!/usr/bin/env bash
# Exercise the exact exported Verilog seen by Yosys, with only the external SRAM behavior added.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
source_v=$(realpath -e "${SOC_RELEASE_RTL:-$here/generated/morphcore_soc.v}")
out=${SOC_RELEASE_RESULTS:-$here/results/release-regression}
source_hash=$(sha256sum "$source_v" | cut -d ' ' -f 1)
workdir="$cache/soc-flat-check/$source_hash"
mkdir -p "$workdir"
cp "$source_v" "$workdir/release.v"
printf '%s  %s\n' "$source_hash" "$workdir/release.v" | sha256sum --check --status
mkdir -p "$out"/{restart,chain}
launch=(docker run --rm --network none --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$workdir:/build" -v "$out:/out" -w /build -e SOC_RELEASE_ALL="${SOC_RELEASE_ALL:-0}")
"${launch[@]}" morphcore-ibex:3.8.1 bash -ec '
  mkdir -p /build/obj_dir
  verilator --cc --exe --build -j 2 --unroll-count 72 -Wno-UNOPTFLAT -Wno-fatal \
    --top-module morphcore_soc --Mdir /build/obj_dir \
    /build/release.v \
    /project/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v \
    /project/experiments/soc_system/tb/serial_main.cc >/build/build.log 2>&1 || { tail -50 /build/build.log; exit 1; }
  sim=/build/obj_dir/Vmorphcore_soc
  frames=/project/models/mnist/frames
  cd /out/restart
  "$sim" restart "$frames/int8_0.bin" >sim.log 2>&1
  cd /out/chain
  "$sim" chain "$frames/mixed_1.bin" "$frames/int4_2.bin" >sim.log 2>&1
  if [[ "$SOC_RELEASE_ALL" == 1 ]]; then
    for file in "$frames"/*.bin; do
      id=$(basename "$file" .bin)
      mkdir -p "/out/$id"; cd "/out/$id"
      "$sim" infer "$file" >sim.log 2>&1
    done
  fi
'
printf '%s  %s\n' "$source_hash" "$source_v" > "$out/converted.sha256"
python3 "$here/check_continuity.py" "$out" | tee "$out/checks.log"
if [[ "${SOC_RELEASE_ALL:-0}" == 1 ]]; then
  python3 "$here/check_inference.py" --results "$out" --json "$out/inference.json" | tee "$out/inference-checks.log"
fi
