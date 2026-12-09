#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
attempt=${1:-1}
[[ "$attempt" =~ ^[1-9][0-9]*$ ]]
tag=closure-lvs-signal-120r-20261206
if [[ "$attempt" != 1 ]]; then tag="$tag-retry$attempt"; fi
out=$evidence/$tag
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
name=morphcore-$tag

grep -Fx 'Control LVS passed' "$work/lvs-control/stage.txt"
test -s "$work/lvs-control/wire-partition.json"
docker image inspect "$image" >/dev/null
if docker container inspect "$name" >/dev/null 2>&1; then
  printf '%s\n' "Container $name already exists" >&2
  exit 1
fi
mkdir "$out"
mkdir "$out/extension" "$out/drivers" "$out/lvs-proof"
cp "$work"/{prepare-route.tcl,route-native.tcl,overnight.py,start-overnight.sh} "$out/drivers/"
cp "$work/lvs-control"/{input-check.log,boundaries.lylvs,extraction.log,tie-cdl-proof.json,wire-partition.json} "$out/lvs-proof/"
cp "$work/../.."/{closure-port-metal.py,closure-fill-audit.tcl,normalize-312-tie-lvs.py} "$out/lvs-proof/"
cp "$root/physical/soc_sky130hd/sram_lvs/compare_boundaries.py" "$out/lvs-proof/"
cp "$evidence/closure-filled-control/6_final.sdc" "$out/clock.sdc"
sha256sum "$evidence/closure-pdn-final/soc-pdn.odb" "$out/clock.sdc" "$out/lvs-proof/boundaries.lylvs" \
  "$root/physical/soc_sky130hd/artifacts/results/sky130hd/morphcore_soc/e1_round53_80mhz/6_final.spef" \
  > "$out/inputs.sha256"

docker run -d --pull=never --network none --name "$name" \
  --cpus=4 --memory=5700m -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" \
  -v "$out:/closure" -v "$out/extension:/out" -v "$out/drivers:/drivers:ro" \
  --entrypoint python3 "$image" -B -u /drivers/overnight.py > "$out/container-id.txt"
cat "$out/container-id.txt"
