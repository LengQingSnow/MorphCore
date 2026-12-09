#!/usr/bin/env bash
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd)
root=$(cd -- "$p/../.." && pwd)
v=${FLOW_VARIANT:-tt_10ns}; checkpoint=${1:?ODB checkpoint name}; sdc=${2:?SDC checkpoint name}
for name in "$v" "$checkpoint" "$sdc"; do [[ "$name" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2; done
docker run --rm --pull=never --network none --cpus=2 --memory=1100m -v "$root:/morphcore:ro" \
 -v "$HOME/.local/share/morphcore/orfs_flow/flow:/orfs-flow/flow:ro" -v "$p/artifacts:/work:ro" -v "$p/evidence/$v:/evidence" \
 -e FLOW_HOME=/orfs-flow/flow -e CHECKPOINT="$checkpoint" -e VARIANT="$v" -e STAGE_SDC="$sdc" \
 --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad morphcore-orfs-agent:local \
 -threads 2 -no_init -exit /morphcore/physical/soc_sky130hd/path-profile.tcl 2>&1 | tee "$p/evidence/$v/$checkpoint-profile.log"
