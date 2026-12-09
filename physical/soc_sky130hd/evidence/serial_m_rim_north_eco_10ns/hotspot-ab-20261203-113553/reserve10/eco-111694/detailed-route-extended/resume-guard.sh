set -eu
engine=$(pidof dockerd | awk '{print $1}')
cli=/mnt/host/wsl/docker-desktop/cli-tools/usr/bin/docker
dr() { "$cli" -H "unix:///proc/$engine/root/run/docker.sock" "$@"; }
trial=2cb8c5ab700073c3482e12d37f8d07aed604aa3dfb7c5fe942f7f359f4c1090a
old=025933ef296335edfa8866fbb515f40b28d1c5b0c0930155735926458a562ba4
cg=/sys/fs/cgroup/docker/$trial

folder=/mnt/host/e/Workspace/OpenROAD/2_MorphCore/physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/eco-111694/detailed-route-extended
cd "$folder"
echo "$(date -Is) watching resumed OpenROAD process"
low=0
while test -d "$cg"; do
    if grep -Eq '"state": "(complete|router_exited_without_database_confirmation)"' resume-status.json; then
        date -Is
        cat resume-status.json
        # OpenROAD already finished here. Let the original parent reap it.
        dr kill --signal=CONT "$trial" || :
        exit 0
    fi
    if test "$(cat "$cg/cgroup.freeze")" = 1; then
        echo "$(date -Is) candidate paused with live state"
        exit 0
    fi
    kb=$(awk '/^(MemAvailable|SwapFree):/ {sum+=$2} END {print sum}' /proc/meminfo)
    if test "$kb" -lt 768000; then
        low=$((low+1))
        if test "$low" -ge 6; then
            dr pause "$trial"
            {
                date -Is
                echo "stop_trigger=memory_pressure_${kb}_kiB"
                cat "$cg/cgroup.events"
                dr top "$trial" -eo pid,stat,time,comm
            } > resume-pause-receipt.txt
            cat resume-pause-receipt.txt
            exit 0
        fi
    else
        low=0
    fi
    sleep 5
done
echo "$(date -Is) candidate container no longer running"
