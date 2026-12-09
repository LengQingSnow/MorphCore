#!/usr/bin/env bash
set -euo pipefail
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
p=$root/physical/soc_sky130hd
e=$p/evidence/e1_round53_80mhz
src=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
flows=/home/openroad/.local/share/morphcore/orfs_flow/flow
base=$p/artifacts/results/sky130hd/morphcore_soc/e1_round53_80mhz
out=$e/closure-signal-prep
input=$e/${1:-south-sram-five-trial}
img=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
mkdir "$out"
cp "$src"/{run-312-signal-prep.sh,closure-signal-prep.tcl} "$out/"
sha256sum "$input/soc-pdn.odb" "$base"/6_final.{sdc,spef} > "$out/inputs.sha256"
docker run --rm --pull=never --network none --name morphcore-312-signal-prep --cpus=3 --memory=3700m \
  -v "$root:/morphcore:ro" -v "$flows:/orfs-flow/flow:ro" -v "$base:/baseline:ro" \
  -v "$input:/input:ro" -v "$out:/closure" --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
  "$img" -no_init -threads 3 -exit /closure/closure-signal-prep.tcl > "$out/prep.log" 2>&1
grep -E '^(SIGNAL_PREP|\[INFO GRT-001[25])' "$out/prep.log"
