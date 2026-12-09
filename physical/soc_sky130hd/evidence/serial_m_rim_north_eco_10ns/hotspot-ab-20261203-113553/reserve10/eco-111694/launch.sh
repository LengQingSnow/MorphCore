set -eu
id=025933ef296335edfa8866fbb515f40b28d1c5b0c0930155735926458a562ba4
pid=$(pidof dockerd | awk '{print $1}')
test "$(cat /proc/$pid/comm)" = dockerd
cli=/mnt/host/wsl/docker-desktop/cli-tools/usr/bin/docker
dr() { "$cli" -H unix:///proc/$pid/root/run/docker.sock "$@"; }
dr inspect -f '{{.State.Status}} paused={{.State.Paused}} {{.State.Pid}} {{.Image}}' "$id"
dr top "$id" -eo pid,time,comm
grep -E 'MemAvailable|SwapFree' /proc/meminfo
test "$(dr inspect -f '{{.State.Paused}}' "$id")" = true
variant=serial_m_rim_north_eco_10ns
root=/run/desktop/mnt/host/e/Workspace/OpenROAD/2_MorphCore
ex=physical/soc_sky130hd/evidence/$variant/hotspot-ab-20261203-113553/reserve10/eco-111694
testroot=/mnt/host/e/Workspace/OpenROAD/2_MorphCore
mode="$1"
case "$mode" in route|route-live*|drive*) ;; *) exit 1 ;; esac
test ! -e "$testroot/$ex/$mode/route.log"
test -d "$testroot/$ex/$mode"
img=$(dr inspect -f '{{.Image}}' "$id")
flow=$(dr inspect -f '{{range .Mounts}}{{if eq .Destination "/orfs-flow/flow"}}{{.Source}}{{end}}{{end}}' "$id")
dr run -d --pull=never --network none --cpus=1 --memory=1400m --memory-swap=2300m --oom-score-adj=500 --name "morphcore-10pct-111694-$mode" \
 -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" \
 -v "$root/physical/soc_sky130hd/artifacts/results/sky130hd/morphcore_soc/$variant:/input:ro" \
 -v "$root/$ex/$mode:/out" -e CASE_NAME="$mode" -e HOTSPOT_RESERVE=0.10 \
 --entrypoint /bin/bash "$img" -c '/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad -no_init -threads 1 -exit /morphcore/'"$ex"'/measure.tcl > /out/route.log 2>&1; rc=$?; echo "$rc" > /out/exit.txt; exit "$rc"'
