#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/native-env.sh"
sed -e "s|/physical/|$p/results/sky130hd/morphcore_soc/$v/|g" -e "s|/libdata/|$p/objects/sky130hd/morphcore_soc/$v/lib/|g" -e "s|/work/|$work/|g" "$here/capture.ys" > "$work/native-capture.ys"
"${cap[@]}" "$ys" -Q -T -ql "$work/fsm-capture-native.log" "$work/native-capture.ys" >/dev/null 2>&1
"${cap[@]}" python3 -B "$here/compare-state.py" | tee "$here/results/fsm-extraction.log"
