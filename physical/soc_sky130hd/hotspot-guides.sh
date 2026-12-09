#!/usr/bin/env bash
# Run one isolated, frozen-placement GRT trial when memory is available.
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd)
proj=$(cd -- "$p/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
v=serial_m_rim_north_eco_10ns
case ${1:-} in control) reserve=0.0;; reserve20) reserve=0.20;; *) exit 2;; esac
r="$p/artifacts/results/sky130hd/morphcore_soc/$v"
e="$p/evidence/$v/hotspot-guides-$1"
mkdir -p "$e"
sha256sum "$r/5_1_grt.odb" "$r/4_cts.sdc" "$p/hotspot-guides.tcl" > "$e/inputs.sha256"
docker run --rm --pull=never --network none --cpus=1 --memory=1400m \
  -v "$r:/input:ro" -v "$flow:/orfs-flow/flow:ro" -v "$proj:/morphcore:ro" -v "$e:/out" \
  -e HOTSPOT_RESERVE="$reserve" --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad morphcore-orfs-agent:local \
  -threads 1 -no_init -exit /morphcore/physical/soc_sky130hd/hotspot-guides.tcl > "$e/route.log" 2>&1
grep -F "HOTSPOT_GUIDE_TRIAL_FINISHED $reserve" "$e/route.log"
