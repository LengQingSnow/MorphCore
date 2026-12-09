#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project=$(cd -- "$experiment/../../.." && pwd)

if [[ $# != 2 || ( "$1" != sim && "$1" != finish ) ]]; then
  printf 'Usage: %s {sim|finish} <output-directory>\n' "$0" >&2
  exit 2
fi

action=$1
mkdir -p -- "$2"
output=$(cd -- "$2" && pwd)

# The candidate already contains its own compute_brick and PE definition.
rtl=(
  experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv
  rtl/processing_element/morphcore_mac.sv
  rtl/pe_array/morphcore_array_2x2.sv
)

if [[ "$action" == sim ]]; then
  tb=tb_morphcore_array_2x2
  cd -- "$output"
  iverilog -g2012 -s "$tb" -o sim.vvp "${rtl[@]/#/$project/}" \
    "$project/verification/testbench/$tb.sv"
  vvp ./sim.vvp | tee simulation.log
  grep -q '^MORPHCORE_ARRAY_2X2 TEST PASSED:' simulation.log
  exit
fi

flow="$HOME/.local/share/morphcore/orfs_flow/flow"
test -f "$flow/Makefile"
tools=/OpenROAD-flow-scripts/tools/install
container_rtl=("${rtl[@]/#//morphcore/}")

docker run --rm --pull=never --network none --cpus=4 --memory=6g \
  -v "$flow:/orfs-flow/flow:ro" -v "$project:/morphcore:ro" -v "$output:/work" \
  -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen \
  --entrypoint make morphcore-orfs-agent:local \
  FLOW_HOME=/orfs-flow/flow WORK_HOME=/work \
  DESIGN_CONFIG=/morphcore/physical/sky130hd/morphcore_array_2x2/config.mk \
  "VERILOG_FILES=${container_rtl[*]}" FLOW_VARIANT=eval6_10ns NUM_CORES=4 \
  "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" \
  KLAYOUT_CMD=/usr/bin/klayout finish 2>&1 | tee "$output/finish.log"
