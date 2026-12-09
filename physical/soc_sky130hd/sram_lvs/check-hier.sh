#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/design.sh"
out="$here/results/$top-$v"
python3 "$here/verify_results.py" > /dev/null
bash "$here/check-embedded.sh" "$@"
bash "$here/export-odb.sh" "$@"
bash "$here/verify-hd-leaves.sh" "$@"
bash "$here/extract-boundaries.sh" "$@"
python3 "$here/compare_boundaries.py" "$out"
python3 "$here/compare_boundaries.py" "$out" --fault --out pin-swap-control.json
bash "$here/bridge-control.sh" "$@"
python3 "$here/signoff_hierarchy.py" "$out" "$count"

