#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
orig=$evidence/closure-lvs-signal-120r-20261206-retry2
last_run=$evidence/closure-merged-reroute-6600m-4t-20261207
seed=$last_run/snapshots/drt_iter15.odb
out=$last_run/resume-from-round15-20261207
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
checksum=cc6ecdd0311ec3f23e322cf197b70fb213223acc3859e96e4dcb373347391960

docker image inspect "$image" >/dev/null
printf '%s  %s\n' "$checksum" "$seed" | sha256sum -c -
mkdir "$out"
mkdir "$out/drivers"
cp "$work"/{reroute-merged.tcl,reroute-merged.py,route-resume-native.tcl,watch-extension.py,start-resume-round15.sh} "$out/drivers/"
sha256sum "$seed" "$orig/clock.sdc" > "$out/inputs.sha256"
printf '%s\n' 'start_project_round=16' 'ram=6600m' 'ram_plus_swap=8g' 'threads=4' 'cumulative_limit=120' > "$out/parameters.txt"
docker run -d --pull=never --network none --name morphcore-resume-round15-6600m-4t-20261207 \
  --cpus=4 --memory=6600m --memory-swap=8g \
  -e MORPHCORE_SEED_ODB=/seed/drt_iter15.odb -e "MORPHCORE_SEED_SHA=$checksum" \
  -e MORPHCORE_START_ROUND=16 -e MORPHCORE_SEED_DRC=127 \
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$orig:/input:ro" \
  -v "$last_run/snapshots:/seed:ro" -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
  --entrypoint python3 "$image" -B -u /drivers/reroute-merged.py > "$out/container-id.txt"
cat "$out/container-id.txt"
