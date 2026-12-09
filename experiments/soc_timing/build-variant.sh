#!/usr/bin/env bash
# Generate an isolated whole-chip source with the tested timing RTL selected at elaboration.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
tag=${1:-cnn_pipe}
[[ "$tag" =~ ^[a-zA-Z0-9_]+$ ]]
dest="$here/variants/$tag"
mkdir -p "$dest/generated" "$cache/soc-timing/$tag"
common=(docker run --rm --network none --user "$(id -u):$(id -g)" -e HOME=/work/user-home -v "$cache:/work:ro"
    -v "$cache/soc-timing/$tag:/work/soc-final" -v "$root:/project:ro"
    -v "$dest/generated:/project/experiments/soc_system/generated")
python3 "$here/freeze.py" "$dest"
for f in "$dest"/rtl/*.sv; do
    name=$(basename "$f")
    if [[ -f "$root/experiments/sram22_array_int8/$name" ]]; then target=/project/experiments/sram22_array_int8/$name
    elif [[ -f "$root/rtl/soc/$name" ]]; then target=/project/rtl/soc/$name
    elif [[ -f "$root/experiments/sram22_1k_finish/$name" ]]; then target=/project/experiments/sram22_1k_finish/$name
    elif [[ "$name" == ibex_prefetch_buffer.sv ]]; then
        target="/work/morphcore-run/build/morphcore_sim_ibex_bringup_1.0/sim-verilator/src/lowrisc_ibex_ibex_core_0.1/rtl/$name"
        test -s "$cache/${target#/work/}"
    else echo "unknown override $name" >&2; exit 2; fi
    common+=(-v "$f:$target:ro")
done
"${common[@]}" morphcore-ibex:3.8.1 bash /project/experiments/soc_system/compile.sh rtl
(cd "$dest/generated" && sha256sum morphcore_soc.v > source.sha256)
python3 "$here/freeze.py" "$dest"
