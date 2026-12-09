#!/usr/bin/env bash
# Runs inside the existing ORFS image. Docker destroys each job's cgroup at exit.
set +e
start=$(date +%s)
klayout "$@"
status=$?
echo "KLayout wall_seconds=$(($(date +%s)-start)) exit=$status"
for f in /sys/fs/cgroup/memory.peak /sys/fs/cgroup/memory.swap.peak /sys/fs/cgroup/memory/memory.max_usage_in_bytes; do
  if [[ -r "$f" ]]; then echo "$f bytes=$(cat "$f")"; fi
done
exit "$status"

