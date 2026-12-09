#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "$0")" && pwd)
project=$(cd -- "$experiment/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
output="${MORPHCORE_ARTIFACT_DIR:-$experiment/artifacts}"
target="${1:-finish}"
if (( $# > 0 )); then shift; fi
tools=/OpenROAD-flow-scripts/tools/install
mkdir -p "$output"

docker run --rm --pull=never --network none --cpus=4 --memory=6g \
  -v "$flow:/orfs-flow/flow:ro" -v "$project:/morphcore:ro" -v "$output:/work" \
  -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen \
  --entrypoint make morphcore-orfs-agent:local \
  FLOW_HOME=/orfs-flow/flow WORK_HOME=/work \
  DESIGN_CONFIG=/morphcore/experiments/sram22_array_int8/config.mk \
  FLOW_VARIANT=tt_10ns NUM_CORES=4 \
  "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" \
  KLAYOUT_CMD=/usr/bin/klayout "$target" "$@" >"$output/finish.log" 2>&1
