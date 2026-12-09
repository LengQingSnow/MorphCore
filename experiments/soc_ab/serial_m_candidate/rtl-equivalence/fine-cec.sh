#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/native-env.sh"
"${cap[@]}" python3 -B "$here/fine-cec.py" "$work" | tee "$here/results/fine-cec.log"
