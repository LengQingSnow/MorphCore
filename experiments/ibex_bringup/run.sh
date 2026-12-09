#!/usr/bin/env bash
# Run from the project's WSL Ubuntu terminal.
set -euo pipefail
project=$(cd "$(dirname "$0")" && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
rev=a99f3d294090e3b975d66d7a1c4c0e9b13c754e8
mkdir -p "$cache" "$project/results"
if [[ ! -d "$cache/ibex/.git" ]]; then
  git init -q "$cache/ibex"
  git -C "$cache/ibex" fetch --depth 1 https://github.com/lowRISC/ibex.git "$rev"
  git -C "$cache/ibex" checkout --detach FETCH_HEAD
fi
[[ $(git -C "$cache/ibex" rev-parse HEAD) == "$rev" ]] || { echo "Wrong Ibex revision in $cache/ibex" >&2; exit 1; }
if ! docker image inspect morphcore-ibex:3.8.1 >/dev/null 2>&1; then
  docker build -t morphcore-ibex:3.8.1 - < "$project/Dockerfile"
fi
mkdir -p "$cache/user-home"
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/work/user-home \
  -e XDG_CACHE_HOME=/work/user-home/.cache -e XDG_CONFIG_HOME=/work/user-home/.config -e XDG_DATA_HOME=/work/user-home/.local/share \
  -v "$cache:/work" -v "$project:/project" morphcore-ibex:3.8.1 \
  bash /project/simulate.sh "${1:-all}"
