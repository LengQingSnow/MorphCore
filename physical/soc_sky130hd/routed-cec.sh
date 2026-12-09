#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
variant=${1:?physical variant or probe}
[[ "$variant" =~ ^[A-Za-z0-9_-]+$ ]]
if [[ "$variant" == probe ]]; then
  top=sram22_probe; macros=1
  inputs="$root/experiments/sram22_1k_finish/artifacts/results/sky130hd/$top/tt_10ns"
else
  top=morphcore_soc; macros=13
  inputs="$here/artifacts/results/sky130hd/$top/$variant"
fi
mode=${2:-final}
case "$mode" in
  final|negative) gate_file="$inputs/6_final.v"; tag=route-cec;;
  grt) gate_file="$here/evidence/$variant/5_1_grt.v"; tag=grt-cec;;
  *) echo 'Expected final, grt, or negative' >&2; exit 2;;
esac
test -s "$inputs/1_synth.v"; test -s "$gate_file"
out="$here/evidence/$variant/$tag-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
gate=/stage.v
if [[ "${2:-}" == negative ]]; then
  [[ "$variant" == probe ]]
  # A copy changes one live external response bit; the original final netlist stays intact.
  python3 - "$inputs/6_final.v" "$out/control.v" <<'PY'
import re,sys,pathlib
text=pathlib.Path(sys.argv[1]).read_text()
text,n=re.subn(r"(\.Q\()rsp_valid(\))",r"\1cec_probe_before_flip\2",text)
if n == 0:
    text,n=re.subn(r"(\.(?:X|Y)\()rsp_valid(\))",r"\1cec_probe_before_flip\2",text)
if n!=1: raise SystemExit(f"expected one rsp_valid driver, saw {n}")
text=text.replace("endmodule","wire cec_probe_before_flip;\nassign rsp_valid = ~cec_probe_before_flip;\nendmodule")
pathlib.Path(sys.argv[2]).write_text(text)
PY
  gate=/out/control.v
fi
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
docker run --rm --network none --memory=2g --cpus=2 --entrypoint python3 \
   -e LEC_CELL_MODEL="${LEC_CELL_MODEL:-liberty}" -e PATH=/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin \
   -v "$here/routed-cec.py:/cec.py:ro" -v "$here/aig-cec.py:/aig-cec.py:ro" -v "$flow:/flow:ro" -v "$inputs:/inputs:ro" \
   -v "$root/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v:/macro.v:ro" \
   -v "$gate_file:/stage.v:ro" -v "$out:/out" -w /out morphcore-orfs-agent:local /cec.py /inputs/1_synth.v "$gate" "$top" "$macros" | tee "$out/console.log"
