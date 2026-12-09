#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/native-env.sh"
"${cap[@]}" python3 -B "$here/check-valid.py" "$work" 2>&1 | tee "$here/results/fsm-invariant.log"
