#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "$0")" && pwd)
project=$(cd -- "$experiment/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
output="${MORPHCORE_ARTIFACT_DIR:-$experiment/artifacts}"
docker run --rm --pull=never --network none -e MORPHCORE_DESIGN_NAME \
  -v "$flow:/orfs-flow/flow:ro" -v "$project:/morphcore:ro" -v "$output:/work:ro" \
  --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
  morphcore-orfs-agent:local -no_init -exit /morphcore/experiments/sram22_array_int8/check-finish.tcl \
  | tee "$output/sram-physical-check.log"
