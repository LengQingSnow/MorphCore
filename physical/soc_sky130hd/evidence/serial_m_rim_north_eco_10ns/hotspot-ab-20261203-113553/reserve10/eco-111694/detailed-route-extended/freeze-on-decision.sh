#!/bin/sh
set -eu
target=morphcore-soc-10pct-drt-extended-20261203
engine=$(pidof dockerd | awk '{print $1}')
cli=/mnt/host/wsl/docker-desktop/cli-tools/usr/bin/docker
docker() { "$cli" -H "unix:///proc/$engine/root/run/docker.sock" "$@"; }
folder=$(cd "$(dirname "$0")" && pwd)
cd "$folder"
container_id=$(docker inspect -f '{{.Id}}' "$target")
test "$container_id" = 2cb8c5ab700073c3482e12d37f8d07aed604aa3dfb7c5fe942f7f359f4c1090a
printf '%s armed for %s, pid %s\n' "$(date -Is)" "$container_id" "$$"
cpu_path="/sys/fs/cgroup/docker/$container_id"
test -r "$cpu_path/cgroup.events"
low=0
while test -d "$cpu_path"; do
    trigger=
    for f in round*-decision.json; do
        test -f "$f" || continue
        if grep -Eq '"continue":[[:space:]]*false' "$f"; then
            trigger="$f"
            break
        fi
    done
    # Preempt the inner watcher's emergency termination by a small margin.
    if test -z "$trigger"; then
        kb=$(awk '/^(MemAvailable|SwapFree):/ {sum+=$2} END {print sum}' /proc/meminfo)
        if test "$kb" -lt 850000; then
            low=$((low+1))
            if test "$low" -ge 20; then
                trigger="memory_pressure_${kb}_kiB"
            fi
        else
            low=0
        fi
    fi
    if test -n "$trigger"; then
        printf '%s trigger %s\n' "$(date -Is)" "$trigger"
        docker pause "$container_id"
        test "$(docker inspect -f '{{.State.Paused}}' "$container_id")" = true
        test "$(awk '$1=="frozen" {print $2}' "$cpu_path/cgroup.events")" = 1
        tmp=pause-receipt.tmp
        {
            printf 'time=%s\nstop_trigger=%s\n' "$(date -Is)" "$trigger"
            cat "$cpu_path/cgroup.events"
            docker top "$container_id" -eo pid,stat,time,comm
            if test -f "$trigger"; then cat "$trigger"; fi
        } > "$tmp"
        mv "$tmp" pause-receipt.txt
        printf '%s container frozen, process retained\n' "$(date -Is)"
        exit 0
    fi
    sleep 0.25
done
printf '%s router exited on its own\n' "$(date -Is)"
