#!/usr/bin/env bash
set -euo pipefail
p=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
e=/mnt/e/Workspace/OpenROAD/2_MorphCore
b=$e/physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-round48-acceptance-20261207
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
args=(--rm --pull=never --network none --memory=1800m --cpus=1 -e QT_QPA_PLATFORM=offscreen
    -v "$e:/morphcore:ro" -v "$b:/candidate:ro" -v "$flow:/orfs-flow/flow:ro"
    -v "$p/uart-pilot:/pilot" -v "$p/verify-uart-metal.py:/check.py:ro" --entrypoint klayout)
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
docker run "${args[@]}" "$image" -b -rd design_name=morphcore_soc -rd in_def=/pilot/uart-joined.def \
  -rd 'in_files=/orfs-flow/flow/platforms/sky130hd/gds/sky130_fd_sc_hd.gds /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.gds' \
  -rd seal_file= -rd out_file=/pilot/uart-joined.gds -rd tech_file=/candidate/klayout.lyt \
  -rd layer_map= -r /orfs-flow/flow/util/def2stream.py > "$p/uart-pilot/stream.log" 2>&1
docker run "${args[@]}" "$image" -b -r /check.py -rd before_gds=/candidate/6_final.gds \
  -rd after_gds=/pilot/uart-joined.gds > "$p/uart-pilot/metal-xor.json"
