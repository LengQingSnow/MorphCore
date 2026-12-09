#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round48-acceptance-20261207
trial=$evidence/closure-round48-electrical-antenna-20261208
prior=$trial/resume-from-round59-20261208
out=$trial/continue-to-150
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9

bash -n "$work/continue-to-120-container.sh"
grep -q '^CLOSURE_ROUTE_RESUME first_project_round=60 native_end_iter=60$' "$prior/resume-route.log"
mkdir "$out"
mkdir "$out/drivers"
cp "$work"/{continue-to-120-container.sh,start-continue-to-150.sh,postroute-route.tcl,postroute-load.tcl,archive-route-snapshots.py} "$out/drivers/"
id=$(docker run -d --pull=never --network none --name morphcore-postroute-continue150-20261208 \
  --cpus=4 --memory=7000m --memory-swap=8g \
  -e CLOSURE_PRIOR_PREFIX=resume59 -e CLOSURE_PRIOR_OFFSET=60 -e CLOSURE_PRIOR_LOG=resume-route.log \
  -e CLOSURE_PROJECT_LIMIT=150 -e CLOSURE_ARCHIVE_SNAPSHOTS=1 \
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro" \
  -v "$prior:/prior:ro" -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
  --entrypoint bash "$image" /drivers/continue-to-120-container.sh)
printf '%s\n' "$id" > "$out/container-id.txt"
docker inspect --format '{{.Name}} {{.State.Status}} {{.HostConfig.Memory}}' "$id"
