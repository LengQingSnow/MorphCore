#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "$0")" && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
output="$experiment/artifacts_rstb_local"
image=morphcore-orfs-agent:local

docker run --rm --pull=never --network none -e QT_QPA_PLATFORM=offscreen \
  -v "$flow:/orfs-flow/flow:ro" -v "$experiment:/probe:ro" -v "$output:/work:ro" \
  --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
  "$image" -no_init -exit /probe/check-finish.tcl | tee "$output/sram-physical-check.log"

docker run --rm --pull=never --network none -e QT_QPA_PLATFORM=offscreen \
  -v "$experiment:/probe:ro" -v "$output:/work:ro" \
  --entrypoint /usr/bin/klayout "$image" -b -r /probe/check-gds.py | tee "$output/sram-gds-check.log"
