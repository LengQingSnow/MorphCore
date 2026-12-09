#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
mode=${1:-boot}
case "$mode" in boot|infer|build|rtl) ;; *) echo 'expected boot, infer, build or rtl' >&2; exit 2;; esac
[[ $(git -C "$cache/ibex" rev-parse HEAD) == a99f3d294090e3b975d66d7a1c4c0e9b13c754e8 ]]
launch=(docker run --rm --user "$(id -u):$(id -g)" -e HOME=/work/user-home -e XDG_CACHE_HOME=/work/user-home/.cache -v "$cache:/work" -v "$root:/project:ro")
mkdir -p "$here/generated" "$here/results/boot"
if [[ "$mode" == rtl ]]; then
  "${launch[@]}" -v "$here/generated:/project/experiments/soc_system/generated" morphcore-ibex:3.8.1 bash /project/experiments/soc_system/compile.sh rtl
  exit
fi
if [[ "$mode" == build || "$mode" == boot || ! -x "$cache/soc-final/obj_dir/Vmorphcore_soc" ]]; then
  "${launch[@]}" morphcore-ibex:3.8.1 bash /project/experiments/soc_system/compile.sh sim
fi
if [[ "$mode" == build ]]; then exit; fi
if [[ "$mode" == infer ]]; then
  frame=$(realpath -e "$2")
  mkdir -p "$3"; out=$(realpath "$3")
  launch+=(-v "$frame:/input.bin:ro")
else out="$here/results/boot"; fi
"${launch[@]}" -v "$out:/out" -w /out morphcore-ibex:3.8.1 \
   /work/soc-final/obj_dir/Vmorphcore_soc "$mode" /input.bin >"$out/sim.log" 2>&1 || { tail -30 "$out/sim.log"; tail -c 300 "$out/uart.log"; exit 1; }
tail -3 "$out/sim.log"
