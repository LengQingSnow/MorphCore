#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round48-acceptance-20261207
prior=$evidence/closure-round48-electrical-antenna-20261208
out=$prior/continue-to-120
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9

bash -n "$work/continue-to-120-container.sh"
mkdir -p "$out/drivers"
cp "$work"/{continue-to-120-container.sh,start-continue-to-120-container.sh,postroute-route.tcl,postroute-load.tcl} "$out/drivers/"
id=$(docker run -d --pull=never --network none --name morphcore-postroute-continue120-20261208 \
  --cpus=4 --memory=7000m --memory-swap=8g \
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro" \
  -v "$prior:/prior:ro" -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
  --entrypoint bash "$image" /drivers/continue-to-120-container.sh)
printf '%s\n' "$id" > "$out/container-id.txt"
docker inspect --format '{{.Name}} {{.State.Status}} {{.HostConfig.Memory}}' "$id"
