#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round113-acceptance-20261208
out=$evidence/closure-round113-targeted-20261208
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
ord=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad
prefix=targeted1
mode=${1:-prepare}

common=(--pull=never --network none --ulimit core=0:0 -e "CLOSURE_PREFIX=$prefix"
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro"
  -v "$out:/closure" -v "$out/drivers:/drivers:ro")

case "$mode" in
  prepare)
    mkdir "$out"
    mkdir "$out/drivers"
    cp "$work"/{start-round113-targeted.sh,postroute-load.tcl,postroute-electrical.tcl,postroute-near-sram.tcl,postroute-add-diodes.tcl,plan-postroute-diodes.py,round113-driver-overrides.tcl,postroute-route.tcl,archive-route-snapshots.py} "$out/drivers/"
    cp "$work"/{round113-diagnostics.json,round113-residual.json} "$out/"
    grep '/round113-drc0.odb$' "$baseline/round113-seed.sha256" | sha256sum -c > "$out/input-check.log"
    grep -E '/6_final\.(sdc|spef)$' "$baseline/final-files.sha256" | sha256sum -c >> "$out/input-check.log"
    python3 - "$out/round113-diagnostics.json" "$out/round113-residual.json" > "$out/deferred-antenna-nets.txt" <<'PY'
import json
from pathlib import Path
import re
import sys

electrical, antenna = (json.loads(Path(name).read_text(encoding="utf-8-sig")) for name in sys.argv[1:])
clocks = {name for name in antenna["antenna_violations"] if re.search(r"clk|clock", name)}
for name in sorted(set(electrical["nets_with_both_antenna_and_electrical"]) | clocks):
    print(name)
PY
    python3 "$out/drivers/plan-postroute-diodes.py" "$baseline/antenna.rpt" \
      "$baseline/sta-slew-cap-violators.rpt" "$flow/platforms/sky130hd/lef/sky130_fd_sc_hd.tlef" \
      "$flow/platforms/sky130hd/lef/sky130_fd_sc_hd_merged.lef" "$out/$prefix-diode-targets.tsv" \
      "$out/deferred-antenna-nets.txt" > "$out/$prefix-diode-targets.json"
    docker run --rm "${common[@]}" --name morphcore-round113-targeted-prep-20261208 \
      --cpus=4 --memory=3800m -e CLOSURE_ODB=/acceptance/round113-drc0.odb \
      -e CLOSURE_SPEF=/acceptance/6_final.spef -e CLOSURE_NEAR_SRAM=1 -e CLOSURE_MANUAL_DIODE=1 \
      -e CLOSURE_DRIVER_OVERRIDES=/drivers/round113-driver-overrides.tcl -e 'CLOSURE_MAX_DISPLACEMENT=45 45' \
      --entrypoint "$ord" "$image" -no_init -threads 4 -exit /drivers/postroute-electrical.tcl \
      > "$out/prep.log" 2>&1
    grep -Fx "$prefix"'_prepared' "$out/stage.txt"
    sha256sum "$out/$prefix-edited.odb" > "$out/edited.sha256"
    ;;
  route)
    sha256sum -c "$out/edited.sha256"
    id=$(docker run -d "${common[@]}" --name morphcore-round113-targeted-route-20261208 \
      --cpus=4 --memory=7000m --memory-swap=8g \
      -e "CLOSURE_ODB=/closure/$prefix-edited.odb" -e CLOSURE_DRT_ITERATIONS=48 \
      --entrypoint python3 "$image" /drivers/archive-route-snapshots.py \
      "/closure/$prefix-snapshots" /closure/route.log \
      "$ord" -no_init -threads 4 -exit /drivers/postroute-route.tcl)
    printf '%s\n' "$id" > "$out/route-container-id.txt"
    docker inspect --format '{{.Name}} {{.State.Status}} {{.HostConfig.Memory}}' "$id"
    ;;
  *) exit 2 ;;
esac
