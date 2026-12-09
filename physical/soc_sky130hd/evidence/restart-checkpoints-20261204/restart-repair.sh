#!/usr/bin/env bash
set -euo pipefail
pack=$(cd -- "$(dirname -- "$0")" && pwd)
soc=/mnt/e/Workspace/OpenROAD/2_MorphCore
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
tools=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
branch=$1
action=$2
case "$branch" in E0|E1|E3G) ;; *) echo "Choose E0, E1, or E3G" >&2; exit 2 ;; esac
case "$action" in verify|run) ;; *) echo "Choose verify or run" >&2; exit 2 ;; esac
input="$pack/$branch"
output="$pack/$branch-continuation"
(cd "$input" && sha256sum -c SHA256SUMS)
read -r completed < "$input/round.txt"
board=/checkpoint/saved.odb
if [[ "$action" == run ]]; then
  count=$3
  [[ "$count" =~ ^[1-9][0-9]*$ ]] && ((count <= 10)) || { echo "Set the number of repair rounds from 1 to 10." >&2; exit 2; }
  mkdir -p "$output"
  exec 9>"$output/.run.lock"
  flock -n 9 || { echo "This branch is already being continued." >&2; exit 2; }
  while [[ -s "$output/round-$((completed+1)).odb" ]]; do
    completed=$((completed+1))
    board="/out/round-$completed.odb"
  done
else
  count=1
  output="$input"
fi
for ((i=0;i<count;i++)); do
  next=$((completed+1))
  args=(-v "$output:/out:ro")
  if [[ "$action" == run ]]; then args=(-v "$output:/out"); fi
  commands=(docker run --rm --pull=never --network none --cpus=3 --memory=6400m --memory-swap=8g
    -v "$soc:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$input:/checkpoint:ro" -v "$pack:/driver:ro"
    "${args[@]}" -e "MORPH_RESUME_ACTION=$action" -e "MORPH_RESUME_BOARD=$board" -e "MORPH_RESUME_NEXT=$next"
    --entrypoint "$tools" "$image" -no_init -threads 3 -exit /driver/restart-repair.tcl)
  if [[ "$action" == verify ]]; then
    "${commands[@]}"
  else
    "${commands[@]}" 2>&1 | tee "$output/round-$next.log"
    test -s "$output/round-$next.odb"
    completed=$next
    board="/out/round-$next.odb"
  fi
done
