#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
rev=a99f3d294090e3b975d66d7a1c4c0e9b13c754e8
mode=${1:-all}
case "$mode" in all|unit|integration) ;; *) echo "expected all, unit or integration" >&2; exit 2;; esac
mkdir -p "$here/results"
if [[ "$mode" != integration ]]; then
  cd "$root/agents/siliconcrew"
  py=${SILICONCREW_PYTHON:-$HOME/.local/share/morphcore/siliconcrew-codex-0.172.0/bin/python}
  PYTHONPATH=. PYTHONDONTWRITEBYTECODE=1 "$py" "$here/tb/run_unit.py" "$root"
fi
if [[ "$mode" != unit ]]; then
  [[ $(git -C "$cache/ibex" rev-parse HEAD) == "$rev" ]]
  docker run --rm --user "$(id -u):$(id -g)" -e HOME=/work/user-home \
    -e XDG_CACHE_HOME=/work/user-home/.cache -e XDG_CONFIG_HOME=/work/user-home/.config \
    -e XDG_DATA_HOME=/work/user-home/.local/share -v "$cache:/work" -v "$root:/project:ro" \
    -v "$here/results:/results" morphcore-ibex:3.8.1 bash /project/experiments/system_bus/simulate.sh
fi
