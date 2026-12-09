#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
cache=${SRAM_LVS_CACHE:-$HOME/projects/morphcore-sram-lvs}
base=/project/physical/soc_sky130hd/sram_lvs
g=/project/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.gds
c=(docker run --rm --pull=never --network none --cpus=2 --memory=3g --user "$(id -u):$(id -g)" -e QT_QPA_PLATFORM=offscreen -v "$root:/project:ro" -v "$cache/jobs/mask-flat:/work:ro" -v "$here/results:/out" --entrypoint klayout morphcore-orfs-agent:local -b)
"${c[@]}" -r "$base/contact_audit.py" -rd gds="$g" -rd outdir=/out
"${c[@]}" -r "$base/check_masks.py" -rd hier="$g" -rd flat=/work/mask-flat.gds -rd output=/out/preflatten-xor.json
"${c[@]}" -r "$base/check_strap_gates.py" -rd gds="$g" -rd ext=/work/physical_macro_flat.ext -rd output=/out/strap-gate-audit.json

