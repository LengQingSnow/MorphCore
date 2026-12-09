#!/usr/bin/env bash
# Prove the same prepared images without materializing thousands of separate EQY cone copies.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
run=$(realpath -e "${1:?provide a compact-lec run directory}")
[[ "$run" == "$here/evidence/"*"/compact-lec/"* ]]
test -s "$run/proof/gold.il"; test -s "$run/proof/gate.il"
python3 "$here/check_lec_ports.py" "$run/proof/gold.il" "$run/proof/gate.il" > "$run/ports.log"
out="$run/direct-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
cat >"$out/proof.ys" <<'YS'
read_rtlil /inputs/gold.il
hierarchy -top morphcore_soc
rename morphcore_soc gold
design -stash ref
read_rtlil /inputs/gate.il
hierarchy -top morphcore_soc
rename morphcore_soc gate
design -copy-from ref gold
equiv_make gold gate miter
hierarchy -top miter
clk2fflogic
opt_clean
equiv_status
equiv_simple -short -seq 1
equiv_status
equiv_induct -seq 2
equiv_status -assert
YS
variant=$(basename "$(dirname "$(dirname "$run")")")
name="morphcore-direct-$variant-$(date +%s)"
docker run -d --name "$name" --network none --cpus=2 --memory=3g --memory-swap=5g \
  -v "$run/proof:/inputs:ro" -v "$out:/out" --entrypoint bash morphcore-orfs-agent:local -ec \
  'cd /out; /OpenROAD-flow-scripts/tools/install/yosys/bin/yosys -ql proof.log proof.ys'
echo "$name"
