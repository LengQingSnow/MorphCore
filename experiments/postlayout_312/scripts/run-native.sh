#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
project=$(cd -- "$here/../../.." && pwd)
work="$HOME/projects/morphcore-postlayout-312"
image=ghcr.io/hdl/sim/osvb@sha256:6fc999d943f1b8f8c49e7221459ae01e57afd33f7e73c3734b9a65be25e7f434
cd "$work"
simlib="$work/sky130A/libs.ref/sky130_fd_sc_hd/verilog"
if [[ ! -r "$simlib/sky130_fd_sc_hd.v" ]]; then
  tar -xf "${SOC_SKY130_HD_ARCHIVE:-$HOME/projects/morphcore-sram-lvs/sky130_fd_sc_hd.tar.zst}" \
    sky130A/libs.ref/sky130_fd_sc_hd/verilog/primitives.v \
    sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v
fi
mkdir -p "$work/zero"
docker run --rm --pull=never --network none --cpus=2 --memory=6g \
  --user "$(id -u):$(id -g)" -v "$work:/work" -v "$here:/scripts:ro" \
  -v "$project/experiments/sram22_1k_finish/macro:/sram:ro" -v "$simlib:/lib-sky:ro" \
  -w /work/zero --entrypoint bash "$image" -c '
    set -euo pipefail
    iverilog -V > tool-version.log 2>&1
    iverilog -g2012 -DFUNCTIONAL -s tb_boot -o sim.vvp \
      /scripts/tb_boot.sv /work/6_final.v /lib-sky/primitives.v /lib-sky/sky130_fd_sc_hd.v \
      /sram/sram22_256x32m4w8.v > compile.log 2>&1 || { tail -35 compile.log; exit 1; }
    vvp sim.vvp +uart=uart.log > sim.log 2>&1 || { tail -35 sim.log; exit 1; }
    grep -F POSTLAYOUT_BOOT_PASS sim.log
  '
cmp "$work/zero/uart.log" "$project/experiments/soc_system/results/boot/uart.log"
out="$project/output/postlayout-312/icarus-functional"
mkdir -p "$out"
cp "$work/zero/"{compile,sim,uart,tool-version}.log "$out/"
