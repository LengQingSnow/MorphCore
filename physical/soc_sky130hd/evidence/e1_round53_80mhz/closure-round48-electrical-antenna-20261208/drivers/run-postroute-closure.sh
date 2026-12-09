#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round48-acceptance-20261207
route=$evidence/closure-merged-reroute-6600m-4t-20261207/resume-from-round15-20261207
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
out=$evidence/closure-round48-electrical-antenna-20261208
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
mode=$1

case "$mode" in
  electrical)
    mkdir "$out"
    mkdir "$out/drivers"
    cp "$work"/{postroute-load.tcl,postroute-electrical.tcl,run-postroute-closure.sh} "$out/drivers/"
    printf '%s  %s\n' b10922aa75e6a0fdad3d5c9cc5288045402909c3721640978a3b59b8fac9193c "$route/native-final.odb" | sha256sum -c > "$out/source-check.log"
    cd "$baseline"
    grep -E '/6_final\.(sdc|spef)$' final-files.sha256 | sha256sum -c >> "$out/source-check.log"
    board=/routed/native-final.odb
    ;;
  *)
    echo "Invalid closure mode: $mode" >&2
    exit 2
    ;;
esac

docker run --rm --pull=never --network none --name morphcore-postroute-$mode-20261208 \
  --cpus=4 --memory=6600m --memory-swap=8g -e "CLOSURE_ODB=$board" \
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro" \
  -v "$route:/routed:ro" -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
  --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$image" \
  -no_init -threads 4 -exit /drivers/postroute-$mode.tcl > "$out/$mode.log" 2>&1
