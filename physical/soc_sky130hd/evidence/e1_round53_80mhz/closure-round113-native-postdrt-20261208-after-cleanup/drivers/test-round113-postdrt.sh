#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round113-acceptance-20261208
out=$evidence/closure-round113-native-postdrt-20261208
if [[ ${MORPHCORE_NATIVE_RETRY:-0} == 1 ]]; then
  out=$out-after-cleanup
fi
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
prefix=round113native
mode=$1
if [[ "$mode" == control || ${2:-} == control ]]; then
  prefix=round113same
fi

common=(--pull=never --network none --ulimit core=0:0 -e "CLOSURE_PREFIX=$prefix"
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro"
  -v "$out:/closure" -v "$out/drivers:/drivers:ro")
ord=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad

case "$mode" in
  prepare)
    grep -Fxq 'DRT DRC=0 CONNECTED=1 PROJECT_ROUND=113 NATIVE_ROUND=53' "$baseline/router-result.txt"
    mkdir "$out"
    mkdir "$out/drivers"
    cp "$work"/{test-round113-postdrt.sh,postroute-load.tcl,postroute-antenna.tcl,postroute-route.tcl,archive-route-snapshots.py} "$out/drivers/"
    grep '/round113-drc0.odb$' "$baseline/round113-seed.sha256" | sha256sum -c > "$out/input-check.log"
    grep '/6_final.sdc$' "$baseline/final-files.sha256" | sha256sum -c >> "$out/input-check.log"
    set +e
    docker run --rm "${common[@]}" --name morphcore-round113-native-postdrt-prep \
      --cpus=2 --memory=3500m -e CLOSURE_ODB=/acceptance/round113-drc0.odb \
      --entrypoint "$ord" "$image" -no_init -threads 2 -exit /drivers/postroute-antenna.tcl \
      > "$out/native-repair.log" 2>&1
    code=$?
    set -e
    printf 'exit_code=%s\n' "$code" > "$out/native-repair-exit.txt"
    if ((code != 0)); then
      tail -n 25 "$out/native-repair.log"
      exit "$code"
    fi
    grep -Fx "${prefix}_prepared" "$out/stage.txt"
    sha256sum "$out/$prefix-edited.odb" > "$out/edited.sha256"
    ;;
  control)
    cp "$work/postroute-antenna.tcl" "$out/drivers/postroute-antenna-control.tcl"
    cp "$work/test-round113-postdrt.sh" "$out/drivers/"
    grep '/round113-drc0.odb$' "$baseline/round113-seed.sha256" | sha256sum -c > "$out/native-control-input-check.log"
    set +e
    docker run --rm "${common[@]}" --name morphcore-round113-native-postdrt-control \
      --cpus=4 --memory=6500m --memory-swap=8g \
      -e CLOSURE_ODB=/acceptance/round113-drc0.odb -e CLOSURE_NATIVE_WARMUP=1 \
      --entrypoint "$ord" "$image" -no_init -threads 4 -exit /drivers/postroute-antenna-control.tcl \
      > "$out/native-control.log" 2>&1
    code=$?
    set -e
    printf 'exit_code=%s\n' "$code" > "$out/native-control-exit.txt"
    if ((code != 0)); then
      tail -n 25 "$out/native-control.log"
      exit "$code"
    fi
    grep -Fx "${prefix}_prepared" "$out/stage.txt"
    sha256sum "$out/$prefix-edited.odb" > "$out/edited-control.sha256"
    ;;
  route)
    sum=edited.sha256
    if [[ "$prefix" == round113same ]]; then sum=edited-control.sha256; fi
    sha256sum -c "$out/$sum"
    docker run --rm "${common[@]}" --name morphcore-round113-native-postdrt-route \
      --cpus=4 --memory=7000m --memory-swap=8g \
      -e "CLOSURE_ODB=/closure/$prefix-edited.odb" -e CLOSURE_DRT_ITERATIONS=64 \
      --entrypoint python3 "$image" /drivers/archive-route-snapshots.py \
      "/closure/$prefix-snapshots" /closure/native-route.log \
      "$ord" -no_init -threads 4 -exit /drivers/postroute-route.tcl \
      > "$out/native-route-archive.log" 2>&1
    grep -Fx "${prefix}_measured" "$out/stage.txt"
    ;;
  *) exit 2 ;;
esac
