#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/native-env.sh"
"${cap[@]}" python3 -B "$here/whole-fsm.py" "$root" 2>&1 | tee "$here/results/whole-fsm.log"
