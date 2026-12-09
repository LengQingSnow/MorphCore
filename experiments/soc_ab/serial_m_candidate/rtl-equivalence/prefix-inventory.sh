#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/native-env.sh"
cd "$work"
mkdir -p prefix
cd prefix
printf 'read_rtlil %s/exact/before-dff.il\nwrite_json target.json\n' "$work" > inventory-target.ys
printf 'read_json %s/fsm-rtl-after.json\nhierarchy -top morphcore_soc\nmemory -nordff\nopt_clean\nwrite_json source.json\n' "$work" > inventory-source.ys
for side in target source; do "${cap[@]}" "$ys" -Q -T -ql "$side.log" "inventory-$side.ys" > /dev/null; done
"${cap[@]}" python3 -B "$here/prefix-inventory.py" "$work" | tee "$here/results/prefix-inventory.log"
