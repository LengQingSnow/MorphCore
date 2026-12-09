#!/bin/bash
set -eu
base=/out/guided-a-20261204
steps=$base/five
mkdir -p "$steps"
bin=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad
test -s "$base/five-gate.json"
python3 - "$base/five-gate.json" "$GUIDED_BASE" <<'PY'
import json,sys
with open(sys.argv[1]) as src:
    gate=json.load(src)
assert gate["accepted"] and gate["input_odb"]==sys.argv[2],gate
PY
hold() {
  printf '%s\n' "$*" > "$steps/hold.tmp"
  mv "$steps/hold.tmp" "$steps/hold.ready"
  while test ! -e "$steps/leave-hold"; do sleep 5; done
}
for n in 1 2 3 4 5; do
  export GUIDED_ROUND="$n"
  if ! "$bin" -no_init -threads 2 -exit /out/guided-repair-round.tcl > "$steps/round-$n.log" 2>&1; then
    hold "routing-error round=$n last_success=$((n-1))"
    exit 1
  fi
  grep -q "^REPAIR_ROUND_COMPLETE $n " "$steps/round-$n.log" || { hold "missing-round-record round=$n"; exit 1; }
  sha256sum "$steps/round-$n.odb" > "$steps/round-$n.sha256"
  grep "^REPAIR_ROUND_COMPLETE $n " "$steps/round-$n.log" >> "$steps/rounds.txt"
  if grep -q "^REPAIR_ROUND_COMPLETE $n 0 " "$steps/round-$n.log"; then
    hold "routed-zero-violations round=$n"
    exit 0
  fi
done
hold "planned-fifth-round round=5"
