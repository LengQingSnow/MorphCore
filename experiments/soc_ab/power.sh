#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
work=${SOC_AB_WORK:-$HOME/projects/morphcore-soc-ab}
variant=${1:?original or eval6}; window=${2:?gemm or frame}
case "$variant" in original|eval6);; *) exit 2;; esac
case "$window" in gemm|frame);; *) exit 2;; esac
io="$work/$variant/power"; mkdir -p "$io"
out="$here/results/$variant"
rel=results/sky130hd/morphcore_soc/tt_10ns/1_synth.v
case "$variant" in
  original) src="$work/original/orfs/$rel";;
  eval6) src="$root/physical/soc_sky130hd/artifacts/$rel";;
esac
if [[ -f "$work/$variant/replay/1_synth.v" ]]; then src="$work/$variant/replay/1_synth.v"; fi
sha=$(sha256sum "$src" | cut -d' ' -f1)
# Consume one immutable input per variant, rebuilding the connectivity map if the netlist changes.
if [[ ! -s "$io/mapped.json" || ! -f "$io/source_sha" || $(cat "$io/source_sha") != "$sha" ]]; then
  sed -E 's/^([[:space:]]*(wire|input|output) +)signed +/\1/' "$src" > "$io/mapped.v"
  docker run --rm --pull=never --network none --cpus=1 --memory=1800m --user "$(id -u):$(id -g)" \
    -v "$io:/input" -v "$root:/project:ro" --entrypoint bash morphcore-orfs-agent:local -c '
      p=/OpenROAD-flow-scripts/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
      s=/project/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
      /OpenROAD-flow-scripts/tools/install/yosys/bin/yosys -Q -T -p "read_liberty -lib -ignore_miss_dir -ignore_miss_func $p; read_liberty -lib -ignore_miss_dir -ignore_miss_func $s; read_verilog /input/mapped.v; hierarchy -check -top morphcore_soc; write_json /input/mapped.json" ' > "$out/connectivity.log" 2>&1
  echo "$sha" > "$io/source_sha"
fi
sdc="$root/physical/soc_sky130hd/constraint.sdc"
if [[ -f "$work/replay/constraint.sdc" ]]; then sdc="$work/replay/constraint.sdc"; fi
cp "$io/source_sha" "$out/mapped-sha256.txt"
python3 -B "$here/map_activity.py" "$io/mapped.json" "$out/$window.saif" "$io/mapped.saif" > "$out/$window-map.json"
docker run --rm --pull=never --network none --cpus=1 --memory=1800m --user "$(id -u):$(id -g)" \
  -v "$io:/input:ro" -v "$sdc:/ab.sdc:ro" -v "$root:/project:ro" --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
  morphcore-orfs-agent:local -no_init -exit /project/experiments/soc_ab/power.tcl > "$out/$window-sta.log" 2>&1
grep -E 'worst slack|tns max|[Ss][Aa][Ii][Ff]|^Total|unannotated' "$out/$window-sta.log" | tail -12
