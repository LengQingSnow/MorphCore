#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round113-acceptance-20261208
candidate=$evidence/closure-round46-native-antenna-20261208
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
out=$work/round46-postdrt-complete-20261208${MORPHCORE_POSTDRT_SUFFIX:-}
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
ord=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad
input=${MORPHCORE_POSTDRT_INPUT:-$candidate/round46native-after-native.odb}
start=${MORPHCORE_POSTDRT_START:-1}

if [[ $input == "$candidate/round46native-after-native.odb" ]]; then
  sha256sum -c "$candidate/output.sha256"
fi
mkdir "$out" "$out/drivers"
cp "$work"/{start-complete-round46-postdrt.sh,complete-round46-postdrt.tcl,postroute-load.tcl,archive-route-snapshots.py} "$out/drivers/"
sha256sum "$input" > "$out/input.sha256"
grep '/6_final.sdc$' "$baseline/final-files.sha256" | sha256sum -c >> "$out/input.sha256"

id=$(docker run -d --pull=never --network none --read-only --tmpfs /tmp:rw,nosuid,nodev,size=256m --ulimit core=0:0 \
  --name "morphcore-round46-postdrt-complete-20261208${MORPHCORE_POSTDRT_SUFFIX:-}" --cpus=4 --memory=7000m --memory-swap=8g \
  -e CLOSURE_ODB=/input/after-native.odb -e "CLOSURE_START_PASS=$start" \
  -e CLOSURE_ANTENNA_PASSES=5 -e CLOSURE_DRT_ITERATIONS=120 -e MORPHCORE_RECENT_SNAPSHOTS=4 \
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro" \
  -v "$input:/input/after-native.odb:ro" -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
  --entrypoint python3 "$image" /drivers/archive-route-snapshots.py /closure/snapshots /closure/run.log \
  "$ord" -no_init -threads 4 -exit /drivers/complete-round46-postdrt.tcl)
printf '%s\n' "$id" > "$out/container-id.txt"
docker inspect --format '{{.Name}} {{.State.Status}} {{.HostConfig.Memory}}' "$id"
