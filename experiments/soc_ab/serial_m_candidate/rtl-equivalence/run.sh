#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
bash "$here/anchored-replay.sh"
for stage in fsm fsm-gates dff; do bash "$here/stage.sh" "$stage"; done
for script in native-capture whole-fsm check-valid prefix-inventory prefix-optimizations fine-cec check-rom; do bash "$here/$script.sh"; done
