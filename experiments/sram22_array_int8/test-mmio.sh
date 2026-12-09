#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project=$(cd -- "$experiment/../.." && pwd)
sram="$project/experiments/sram22_1k_finish"
pe="$project/experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv"
tmp=$(mktemp -d)
trap 'rm -f -- "$tmp/test.vvp" "$tmp/sim.log" "$tmp/vectors.txt"; rmdir -- "$tmp"' EXIT

sources=(
  "$sram/macro/sram22_256x32m4w8.v"
  "$sram/sram22_probe.sv"
  "$pe"
  "$project/rtl/processing_element/morphcore_mac.sv"
  "$project/rtl/pe_array/morphcore_array.sv"
  "$project/rtl/pe_array/morphcore_array_4x4.sv"
  "$experiment/morphcore_sram_feeder.sv"
  "$experiment/morphcore_sram_int8_k2_direct.sv"
  "$experiment/morphcore_sram_mmio.sv"
)

checker="$experiment/verify_mmio.py"
case "${1:-mmio}" in
  mmio) top=tb_morphcore_sram_mmio ;;
  dma)
    top=tb_morphcore_sram_dma
    sources+=("$experiment/morphcore_dma.sv")
    ;;
  soc|pingpong)
    if [[ "$1" == soc ]]; then
      top=tb_morphcore_npu_subsystem
    else
      top=tb_morphcore_npu_pingpong
    fi
    sources+=("$experiment/morphcore_dma.sv" "$experiment/morphcore_npu_subsystem.sv")
    ;;
  scheduled)
    top=tb_morphcore_npu_scheduled
    checker="$experiment/verify_scheduled.py"
    sources+=("$experiment/morphcore_dma.sv" "$experiment/morphcore_npu_subsystem.sv"
              "$experiment/morphcore_tile_scheduler.sv" "$experiment/morphcore_npu_scheduled.sv")
    ;;
  gemm)
    top=tb_morphcore_npu_gemm
    checker="$experiment/verify_gemm.py"
    sources+=("$experiment/morphcore_dma.sv" "$experiment/morphcore_gemm_scheduler.sv"
              "$experiment/morphcore_npu_gemm.sv")
    ;;
  requant)
    top=tb_morphcore_requant
    checker="$experiment/verify_post.py"
    sources=("$experiment/morphcore_requant.sv")
    ;;
  post)
    top=tb_morphcore_npu_post
    checker="$experiment/verify_post.py"
    sources+=("$experiment/morphcore_dma.sv" "$experiment/morphcore_gemm_scheduler.sv"
              "$experiment/morphcore_npu_gemm.sv" "$experiment/morphcore_argmax.sv"
              "$experiment/morphcore_requant.sv" "$experiment/morphcore_npu_post.sv")
    ;;
  *) printf 'Usage: %s [mmio|dma|soc|pingpong|scheduled|gemm|requant|post] [+vcd=FILE]\n' "$0" >&2; exit 2 ;;
esac
sources+=("$experiment/$top.sv")

iverilog -g2012 -s "$top" -o "$tmp/test.vvp" "${sources[@]}"
if [[ "$top" == tb_morphcore_requant ]]; then
  python3 -B "$checker" vectors "$tmp/vectors.txt"
  vvp "$tmp/test.vvp" "+vectors=$tmp/vectors.txt"
  exit
fi
vvp "$tmp/test.vvp" "${@:2}" | tee "$tmp/sim.log"
if [[ "$top" == tb_morphcore_npu_post ]]; then
  python3 -B "$checker" verify "$tmp/sim.log"
else
  python3 -B "$checker" "$tmp/sim.log"
fi
