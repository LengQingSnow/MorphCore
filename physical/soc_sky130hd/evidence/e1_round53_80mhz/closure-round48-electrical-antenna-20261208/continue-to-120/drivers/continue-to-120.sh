#!/usr/bin/env bash
set -euo pipefail

work=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
evidence=$root/physical/soc_sky130hd/evidence/e1_round53_80mhz
baseline=$evidence/closure-round48-acceptance-20261207
prior=$evidence/closure-round48-electrical-antenna-20261208
out=$prior/continue-to-120
first_container=morphcore-postroute-route-20261208
next_container=morphcore-postroute-continue120-20261208
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
limit=120

status() {
  printf '%s\n' "$*" > "$out/status.tmp"
  mv "$out/status.tmp" "$out/status.txt"
}

case "${1:-queue}" in
  queue)
    test -s "$prior/combined2-route.log"
    docker image inspect "$image" >/dev/null
    old_id=$(docker inspect --format '{{.Id}}' "$first_container" 2>/dev/null || true)
    mkdir "$out"
    mkdir "$out/drivers"
    cp "$work"/{continue-to-120.sh,postroute-route.tcl,postroute-load.tcl} "$out/drivers/"
    status "QUEUED cumulative_limit=$limit"
    nohup bash "$out/drivers/continue-to-120.sh" run "$old_id" </dev/null >"$out/supervisor.log" 2>&1 &
    printf '%s\n' "$!" > "$out/supervisor.pid"
    printf 'supervisor_pid=%s cumulative_limit=%s\n' "$!" "$limit"
    ;;
  run)
    trap 'rc=$?; status "ERROR exit=$rc cumulative_limit=$limit"; exit "$rc"' ERR
    old_id=$2
    if [[ -n "$old_id" ]] && [[ $(docker inspect --format '{{.State.Running}}' "$old_id" 2>/dev/null) == true ]]; then
      status "WAITING_FOR_CURRENT_ROUTE cumulative_limit=$limit container=$old_id"
      docker wait "$old_id" > "$out/original-container-exit.txt" || true
    fi

    log=$prior/combined2-route.log
    routed=$prior/combined2-routed.odb
    result=$(grep -E '^CLOSURE_ROUTE_RESULT combined2 DRC=[0-9]+ CONNECTED=[01]$' "$log" | tail -n 1)
    [[ "$result" =~ DRC=([0-9]+)\ CONNECTED=1$ ]]
    drc=${BASH_REMATCH[1]}
    test -s "$routed"
    last=$(sed -nE 's/.*Start ([0-9]+)(st|nd|rd|th).*iteration\./\1/p; s/.*Skipping iteration ([0-9]+).*/\1/p' "$log" | tail -n 1)
    [[ "$last" =~ ^[0-9]+$ ]]
    if ((drc == 0 || last >= limit)); then
      status "CURRENT_ROUTE_FINAL project_round=$last DRC=$drc cumulative_limit=$limit"
      exit 0
    fi

    first=$((last + 1))
    remaining_index=$((limit - first))
    sha256sum "$routed" "$baseline/6_final.sdc" > "$out/input.sha256"
    status "STARTING_CONTINUATION first_project_round=$first native_end_iter=$remaining_index prior_DRC=$drc cumulative_limit=$limit"
    docker run --rm --pull=never --network none --name "$next_container" \
      --cpus=4 --memory=7000m --memory-swap=8g \
      -e CLOSURE_ODB=/prior/combined2-routed.odb -e CLOSURE_PREFIX=continued \
      -e "CLOSURE_DRT_ITERATIONS=$remaining_index" -e "CLOSURE_RESUME_ROUND=$first" \
      -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$baseline:/acceptance:ro" \
      -v "$prior:/prior:ro" -v "$out:/closure" -v "$out/drivers:/drivers:ro" \
      --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$image" \
      -no_init -threads 4 -exit /drivers/postroute-route.tcl > "$out/continued-route.log" 2>&1
    grep -Fx 'continued_measured' "$out/stage.txt"
    status "CONTINUATION_MEASURED first_project_round=$first cumulative_limit=$limit"
    ;;
  *)
    exit 2
    ;;
esac
