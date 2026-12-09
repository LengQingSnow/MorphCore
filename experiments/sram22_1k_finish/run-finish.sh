#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "$0")" && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
tools=/OpenROAD-flow-scripts/tools/install
output="$experiment/artifacts_rstb_local"
mkdir -p -- "$output"
test -f "$flow/Makefile"

iverilog -g2012 -s tb_sram22_probe -o "$output/tb_sram22_probe.vvp" \
  "$experiment/macro/sram22_256x32m4w8.v" "$experiment/sram22_probe.sv" \
  "$experiment/tb_sram22_probe.sv"
vvp "$output/tb_sram22_probe.vvp" | tee "$output/wrapper-sim.log"

docker run --rm --pull=never --network none --cpus=4 --memory=6g \
  -v "$flow:/orfs-flow/flow:ro" -v "$experiment:/probe:ro" -v "$output:/work" \
  -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen \
  --entrypoint make morphcore-orfs-agent:local \
  FLOW_HOME=/orfs-flow/flow WORK_HOME=/work DESIGN_CONFIG=/probe/config.mk \
  FLOW_VARIANT=tt_10ns NUM_CORES=4 \
  "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" \
  KLAYOUT_CMD=/usr/bin/klayout finish >"$output/finish.log" 2>&1
