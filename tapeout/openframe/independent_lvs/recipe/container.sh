#!/usr/bin/env bash
# Run once per directory. Docker starts the job detached and retains its status.
set -eu
cd /out
export PATH=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin:/OpenROAD-flow-scripts/tools/install/yosys/bin:$PATH
export PYTHONDONTWRITEBYTECODE=1 HOME=/tmp QT_QPA_PLATFORM=offscreen LC_ALL=C.UTF-8
set -o pipefail
if [[ -f run.log ]]; then exit 92; fi
exec >run.log 2>&1
start=$(date +%s)
finish() {
  local rc=$?
  echo "exit=$rc wall_seconds=$(($(date +%s)-start))"
  cat /sys/fs/cgroup/memory.peak /sys/fs/cgroup/memory.events || :
  date -u +%FT%TZ
  echo "$rc" > rc.txt
}
trap finish EXIT
date -u +%FT%TZ
echo "CPU quota $(cat /sys/fs/cgroup/cpu.max)"
test "$(cat /sys/fs/cgroup/cpu.max)" = "400000 100000"
klayout -v
execroot=/job/klvs/recipe
bash "$execroot/$1" "${@:2}"
