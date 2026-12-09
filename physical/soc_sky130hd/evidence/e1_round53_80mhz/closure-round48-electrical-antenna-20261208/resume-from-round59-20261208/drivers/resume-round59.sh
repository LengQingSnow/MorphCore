#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
prior=$evidence/closure-round48-electrical-antenna-20261208
baseline=$evidence/closure-round48-acceptance-20261207
out=$prior/resume-from-round59-20261208
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
old_route=24086172da982a8b94c806512171b8d3c87c46bb427b4402813ec9115d7275a6
old_waiter=39d5d2bd4d5e7edab4aa95fd3fabe881c3328a019bc61758ffe658dc5ecf0200
next=morphcore-postroute-resume59-20261208

args=(--pull=never --network none -e CLOSURE_ODB=/closure/input/round59.odb
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro"
  -v "$out:/closure" -v "$out/input:/closure/input:ro" -v "$out/drivers:/drivers:ro")

case "$1" in
  prepare)
    mkdir "$out"
    mkdir "$out/input" "$out/drivers"
    cp "$work"/{resume-round59.sh,postroute-load.tcl,postroute-route.tcl} "$out/drivers/"
    seed=$prior/combined2-snapshots/drt_iter59.odb
    report=$prior/combined2-drc.rpt-59.rpt
    test "$(grep -c '^violation type:' "$report")" -eq 5
    cp "$seed" "$out/input/round59.odb"
    cp "$report" "$out/input/round59-drc.rpt"
    cmp "$seed" "$out/input/round59.odb"
    sha256sum "$seed" "$out/input/round59.odb" "$out/input/round59-drc.rpt" \
      "$baseline/6_final.sdc" > "$out/input.sha256"
    cat > "$out/drivers/validate-round59.tcl" <<'TCL'
source /drivers/postroute-load.tcl
if {[$block getName] ne "morphcore_soc" || ![design_is_routed]} {error "Invalid or disconnected round-59 seed"}
puts "ROUND59_INPUT_OK"
TCL
    docker run --rm "${args[@]}" --cpus=1 --memory=1600m \
      --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$image" \
      -no_init -threads 1 -exit /drivers/validate-round59.tcl > "$out/input-check.log" 2>&1
    grep -Fx 'ROUND59_INPUT_OK' "$out/input-check.log"
    ;;
  launch)
    grep -Fxq 'ROUND59_INPUT_OK' "$out/input-check.log"
    sha256sum -c "$out/input.sha256" > "$out/restart-input-check.log"
    test -z "$(docker ps -a --filter "name=^/${next}$" --format '{{.ID}}')"
    docker inspect --format '{{.Name}} {{.State.Status}}' "$old_waiter" "$old_route" > "$out/stopped-containers.txt"
    docker stop -t 5 "$old_waiter" >> "$out/stopped-containers.txt"
    docker stop -t 20 "$old_route" >> "$out/stopped-containers.txt"
    test -z "$(docker ps -q --filter "id=$old_waiter" --filter "id=$old_route")"
    printf '%s\n' 'SUPERSEDED_BY_ROUND59_RESUME cumulative_limit=120' > "$prior/continue-to-120/status.txt"
    id=$(docker run -d "${args[@]}" --name "$next" --cpus=4 --memory=7000m --memory-swap=8g \
      -e CLOSURE_PREFIX=resume59 -e CLOSURE_RESUME_ROUND=60 -e CLOSURE_DRT_ITERATIONS=60 \
      --entrypoint bash "$image" -c 'exec /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad -no_init -threads 4 -exit /drivers/postroute-route.tcl > /closure/resume-route.log 2>&1')
    printf '%s\n' "$id" > "$out/container-id.txt"
    docker inspect --format '{{.Name}} {{.State.Status}} {{.HostConfig.Memory}}' "$id"
    ;;
  *) exit 2 ;;
esac
