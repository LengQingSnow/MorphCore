set -eu
variant=serial_m_rim_north_eco_10ns
frozen=025933ef296335edfa8866fbb515f40b28d1c5b0c0930155735926458a562ba4
test "$1" = reserve10
reserve=0.10
# Container mounts use the Docker Desktop engine's own paths.
sock=unix:///proc/160/root/run/docker.sock
test "$(cat /proc/160/comm)" = dockerd
cli=/mnt/host/wsl/docker-desktop/cli-tools/usr/bin/docker
dr() { "$cli" -H "$sock" "$@"; }
test "$(dr inspect -f '{{.State.Paused}}' "$frozen")" = true
img=$(dr inspect -f '{{.Image}}' "$frozen")
flow=$(dr inspect -f '{{range .Mounts}}{{if eq .Destination "/orfs-flow/flow"}}{{.Source}}{{end}}{{end}}' "$frozen")
test -n "$flow"
root=/run/desktop/mnt/host/e/Workspace/OpenROAD/2_MorphCore
phys=physical/soc_sky130hd
experiment="$phys/evidence/$variant/hotspot-ab-20261203-113553"
testroot=/mnt/host/e/Workspace/OpenROAD/2_MorphCore
mkdir -p "$testroot/$experiment/$1"
test ! -e "$testroot/$experiment/$1/route.log"
name="morphcore-grt-ab-113553-$1"
dr run -d --pull=never --network none --cpus=1 --memory=1400m --memory-swap=2300m --oom-score-adj=500 --name "$name" \
  -v "$root/$experiment/reserve10/hotspot-guides.tcl:/morphcore/$phys/hotspot-guides.tcl:ro" \
  -v "$flow:/orfs-flow/flow:ro" -v "$root:/morphcore:ro" \
  -v "$root/$phys/artifacts/results/sky130hd/morphcore_soc/$variant:/input:ro" \
  -v "$root/$experiment/$1:/out" -e HOTSPOT_RESERVE="$reserve" -e AB_SCRIPT="/morphcore/$experiment/measure.tcl" \
  --entrypoint /bin/bash "$img" -c '
    set -u
    sha256sum /input/5_1_grt.odb /input/4_cts.sdc /morphcore/physical/soc_sky130hd/hotspot-guides.tcl "$AB_SCRIPT" /orfs-flow/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib > /out/inputs.sha256 || exit 2
    /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad -threads 1 -no_init -exit "$AB_SCRIPT" > /out/route.log 2>&1
    rc=$?
    printf "%s\n" "$rc" > /out/route.exit
    exit "$rc"'
