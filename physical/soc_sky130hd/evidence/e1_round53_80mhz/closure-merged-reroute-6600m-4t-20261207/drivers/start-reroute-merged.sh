#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
orig=$evidence/closure-lvs-signal-120r-20261206-retry2
tag=closure-merged-reroute-6600m-4t-20261207
out=$evidence/$tag
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9

docker image inspect "$image" >/dev/null
mkdir "$out"
mkdir "$out/drivers"
cp "$work"/{reroute-merged.tcl,reroute-merged.py,watch-extension.py,start-reroute-merged.sh} "$out/drivers/"
cp "$orig/drivers/route-native.tcl" "$out/drivers/"
sha256sum "$orig"/{detailed-input.odb,final.guide,clock.sdc} > "$out/inputs.sha256"
printf '%s\n' 'ram=6600m' 'ram_plus_swap=8g' 'threads=4' 'native_limit=64' 'cumulative_limit=120' > "$out/parameters.txt"
docker run -d --pull=never --network none --name "morphcore-$tag" \
  --cpus=4 --memory=6600m --memory-swap=8g \
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$orig:/input:ro" \
  -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
  --entrypoint python3 "$image" -B -u /drivers/reroute-merged.py > "$out/container-id.txt"
cat "$out/container-id.txt"
