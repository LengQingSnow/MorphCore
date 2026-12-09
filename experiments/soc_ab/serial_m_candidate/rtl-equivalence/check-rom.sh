#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/native-env.sh"
"${cap[@]}" python3 -B "$here/check-rom.py" "$work" "$root" | tee "$here/results/boot-rom.log"
