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
ex=physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/eco-111694/detailed-route-extended
testroot=/mnt/host/e/Workspace/OpenROAD/2_MorphCore
name=morphcore-soc-10pct-drt-extended-20261203
test "$(awk '$1=="frozen"{print $2}' /sys/fs/cgroup/docker/$id/cgroup.events)" = 1
awk '$1=="MemAvailable:" || $1=="SwapFree:" {available+=$2} END {exit (available < 4800000)}' /proc/meminfo
test ! -e "$testroot/$ex/route.log"
short="$testroot/physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/eco-111694/detailed-route-trial"
test "$(dr inspect -f '{{.State.Status}} {{.State.ExitCode}}' morphcore-soc-10pct-drt-trial-20261203)" = "exited 0"
test -s "$short/trial-detail.odb"
short_count=$(awk '/^ROUTE_FINAL_DRVS / {print $2}' "$short/route.log")
test "$short_count" -gt 0
test "$short_count" -lt 30985
echo "SHORT_TRIAL_QUALIFIED $short_count vs 30985"
cat /sys/fs/cgroup/docker/$id/cgroup.events
img=$(dr inspect -f '{{.Image}}' "$id")
flow=$(dr inspect -f '{{range .Mounts}}{{if eq .Destination "/orfs-flow/flow"}}{{.Source}}{{end}}{{end}}' "$id")
test -n "$flow"
dr run -d --pull=never --network none --cpus=3 --memory=6656m --memory-swap=12g --oom-score-adj=700 --name "$name" \
 -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" \
 -v "$root/physical/soc_sky130hd/artifacts/results/sky130hd/morphcore_soc/$variant:/input:ro" \
 -v "$root/$ex:/out" -w /out --entrypoint /bin/bash "$img" -c '
set -eu
p=/morphcore/physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/eco-111694/route-live2
test "$(sha256sum "$p/guides.odb" | cut -d" " -f1)" = 8fa0449bfa12c5a7168af50cfa6a2c9bb25d1671733523dbc5607898705a288f
sha256sum "$p/guides.odb" "$p/route.guide" /input/4_cts.sdc /out/route.tcl /out/watch.py > /out/inputs.sha256
export PYTHONDONTWRITEBYTECODE=1
exec python3 -u /out/watch.py /out/route.tcl
'
