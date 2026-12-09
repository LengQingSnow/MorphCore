#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/native-env.sh"
cd "$work"
mkdir -p prefix
cd prefix
for stage in coarse full; do
 if [[ "$stage" == coarse ]]; then cmd='synth -run coarse:fine -nofsm'; else cmd='synth -top morphcore_soc -nofsm -noabc'; fi
 printf 'read_json %s/fsm-rtl-after.json\nhierarchy -top morphcore_soc\n%s\nwrite_json %s.json\n' "$work" "$cmd" "$stage" > "$stage.ys"
 "${cap[@]}" "$ys" -Q -T -ql "$stage.log" "$stage.ys" > /dev/null
 "${cap[@]}" python3 -B "$here/prefix-inventory.py" "$work" "$stage.json" | tee "$here/results/prefix-$stage-inventory.log"
done
