#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round113-acceptance-20261208
snapshot=$evidence/closure-round113-targeted-20261208/targeted1-snapshots/drt_iter46.odb.gz
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
out=$evidence/closure-round46-native-antenna-20261208${MORPHCORE_NATIVE_VARIANT:-}
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
ord=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad

mkdir "$out"
mkdir "$out/drivers"
cp "$work"/{start-round46-native-antenna.sh,round46-native-antenna.tcl,postroute-load.tcl} "$out/drivers/"
gzip -t "$snapshot"
sha256sum "$snapshot" > "$out/input.sha256"
grep '/6_final.sdc$' "$baseline/final-files.sha256" | sha256sum -c >> "$out/input.sha256"
set +e
docker run --rm --pull=never --network none --read-only --ulimit core=0:0 --cpus=4 --memory=5500m \
  --tmpfs /scratch:rw,nosuid,nodev,size=220m -e CLOSURE_PREFIX=round46native -e CLOSURE_ODB=/scratch/drt_iter46.odb \
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro" \
  -v "$snapshot:/input/drt_iter46.odb.gz:ro" -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
  --entrypoint /bin/bash "$image" -c 'set -euo pipefail; gzip -dc /input/drt_iter46.odb.gz > "$CLOSURE_ODB"; exec "$1" -no_init -threads 4 -exit /drivers/round46-native-antenna.tcl' _ "$ord" \
  > "$out/native-repair.log" 2>&1
code=$?
set -e
printf 'exit_code=%s\n' "$code" > "$out/native-repair-exit.txt"
if [[ -s "$out/round46native-after-native.odb" ]]; then
  sha256sum "$out/round46native-after-native.odb" > "$out/output.sha256"
fi
tail -n 35 "$out/native-repair.log"
exit "$code"
