#!/usr/bin/env bash
set -euo pipefail

out=/closure
original=/prior/combined2-route.log
limit=120

status() {
  printf '%s\n' "$*" > "$out/status.tmp"
  mv "$out/status.tmp" "$out/status.txt"
  printf '%s\n' "$*"
}

trap 'code=$?; status "ERROR exit=$code cumulative_limit=$limit"; exit "$code"' ERR
status "WAITING_FOR_CURRENT_ROUTE cumulative_limit=$limit"
while ! grep -Fxq combined2_measured /prior/stage.txt; do
  if tail -n 45 "$original" | grep -E '^((\[ERROR)|(Signal [0-9]+ received))' >/dev/null; then
    status "CURRENT_ROUTE_FAILED cumulative_limit=$limit"
    exit 1
  fi
  sleep 15
done

result=$(grep -E '^CLOSURE_ROUTE_RESULT combined2 DRC=[0-9]+ CONNECTED=[01]$' "$original" | tail -n 1)
[[ "$result" =~ DRC=([0-9]+)\ CONNECTED=1$ ]]
drc=${BASH_REMATCH[1]}
test -s /prior/combined2-routed.odb
last=$(sed -nE 's/.*Start ([0-9]+)(st|nd|rd|th).*iteration\./\1/p; s/.*Skipping iteration ([0-9]+).*/\1/p' "$original" | tail -n 1)
[[ "$last" =~ ^[0-9]+$ ]]
if ((drc == 0 || last >= limit)); then
  status "CURRENT_ROUTE_FINAL project_round=$last DRC=$drc cumulative_limit=$limit"
  exit 0
fi

first=$((last + 1))
end_iter=$((limit - first))
sha256sum /prior/combined2-routed.odb /acceptance/6_final.sdc > "$out/input.sha256"
sleep 20
status "CONTINUATION_RUNNING first_project_round=$first native_end_iter=$end_iter prior_DRC=$drc cumulative_limit=$limit"
export CLOSURE_ODB=/prior/combined2-routed.odb CLOSURE_PREFIX=continued
export CLOSURE_DRT_ITERATIONS=$end_iter CLOSURE_RESUME_ROUND=$first
/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad -no_init -threads 4 -exit \
  /drivers/postroute-route.tcl > "$out/continued-route.log" 2>&1
grep -Fx 'continued_measured' "$out/stage.txt"
status "CONTINUATION_MEASURED first_project_round=$first cumulative_limit=$limit"
