#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cd "$root/agents/siliconcrew"
py=${SILICONCREW_PYTHON:-$HOME/.local/share/morphcore/siliconcrew-codex-0.172.0/bin/python}
PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=. "$py" "$here/verify.py"
grep -h -E 'WORKLOAD|PRECISION_PYTHON' "$here"/results/{original,eval6}-siliconcrew.log
