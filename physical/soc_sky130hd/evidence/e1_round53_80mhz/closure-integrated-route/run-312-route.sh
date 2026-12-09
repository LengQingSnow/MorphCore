#!/usr/bin/env bash
set -euo pipefail
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
p=$root/physical/soc_sky130hd
e=$p/evidence/e1_round53_80mhz
src=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
prep=$e/closure-signal-prep
baseline=$p/artifacts/results/sky130hd/morphcore_soc/e1_round53_80mhz
out=$e/closure-integrated-route
img=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
mkdir -p "$out"
cp "$src"/{closure-route.tcl,run-312-route.sh,merge-312-def.py,closure-last-pdn.py} "$out/"
cp "$src/closure-merged.def" "$out/merged.def"
cp "$baseline/6_final.sdc" "$out/clock.sdc"
sha256sum "$out/merged.def" "$out/clock.sdc" "$prep/antenna.guide" > "$out/route-inputs.sha256"
args=(--rm --pull=never --network none --name morphcore-312-integrated-drt
  --cpus=4 --memory=5700m -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro"
  -v "$out:/closure" -v "$prep:/prep:ro" --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad)
docker run "${args[@]}" "$img" -no_init -threads 4 -exit /closure/closure-route.tcl > "$out/detail.log" 2>&1
grep -E '^(DRT_PREP|CLOSURE_DRT_)' "$out/detail.log"
