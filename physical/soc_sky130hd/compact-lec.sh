#!/usr/bin/env bash
# Prove the actual implemented netlist with the SKY130 formal cell definitions.
# Match individual mapped register bits to the same bits in elaborated RTL.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
variant=${1:?physical variant}; source_v=$(realpath -e "${2:?gold RTL}")
stage=${3:-rtl-to-synth}
[[ "$variant" =~ ^[a-zA-Z0-9_]+$ ]]
source_rel=$(realpath --relative-to="$root" "$source_v")
[[ "$source_rel" != ../* ]]
work="$here/artifacts/results/sky130hd/morphcore_soc/$variant"
test -s "$work/1_synth.v"
gold="/project/$source_rel"
gate="/inputs/1_synth.v"
if [[ "$stage" == synth-to-finish ]]; then
    gold=/inputs/1_synth.v; gate=/inputs/6_final.v; test -s "$work/6_final.v"
elif [[ "$stage" != rtl-to-synth ]]; then exit 2; fi
seed=${LEC_GROUP_SEED:-}
run="$stage${seed:+-grouped}-$(date +%Y%m%d-%H%M%S)"
out="$here/evidence/$variant/compact-lec/$run"
mkdir -p "$out"
pdktree="$HOME/.local/share/morphcore/orfs_flow/flow"
pdk=/flow/platforms/sky130hd/work_around_yosys/formal_pdk.v
for side in gold gate; do
    echo "[$side]"
    echo 'read_verilog -lib /project/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v'
    if [[ "$stage" == synth-to-finish || "$side" == gate ]]; then echo "read_verilog -sv $pdk"; fi
    if [[ "$side" == gold ]]; then echo "read_verilog -sv $gold"; else echo "read_verilog -sv $gate"; fi
done > "$out/proof.eqy"
cat >> "$out/proof.eqy" <<'EQY'
[script]
hierarchy -check -top morphcore_soc
proc
flatten -noscopeinfo
select -assert-count 13 morphcore_soc/t:sram22_256x32m4w8
expose -evert morphcore_soc/t:sram22_256x32m4w8
opt -full
memory_map
opt -full
techmap
opt -fast
splitnets morphcore_soc/w:*
rename -hide */w:_* */w:*.base.* */w:*$_*.*
setattr -unset src -unset hdlname
opt_clean
check -assert

[collect morphcore_soc]
EQY
if [[ -n "$seed" ]]; then
    python3 "$here/lec-groups.py" "$seed" >> "$out/proof.eqy"
else
    echo 'solo *' >> "$out/proof.eqy"
fi
cat >> "$out/proof.eqy" <<'EQY'

[strategy sat]
use sat
depth 8
EQY
name="morphcore-lec-$variant-$run"
sha256sum "$source_v" "$work/1_synth.v" "$pdktree/platforms/sky130hd/work_around_yosys/formal_pdk.v" > "$out/inputs.sha256"
if [[ "$stage" == synth-to-finish ]]; then sha256sum "$work/6_final.v" >> "$out/inputs.sha256"; fi
if [[ -n "$seed" ]]; then sha256sum "$seed" >> "$out/inputs.sha256"; fi
docker run -d --name "$name" --network none --cpus=2 --memory=3g --memory-swap=4g \
  -v "$here/tools:/stage:ro" -v "$out:/job" -v "$pdktree:/flow:ro" -v "$root:/project:ro" -v "$work:/inputs:ro" \
  -v /usr/lib/python3/dist-packages/click:/runtime/click:ro -e PYTHONPATH=/runtime \
  -e PATH=/stage/eqy/bin:/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin \
  --entrypoint bash morphcore-orfs-agent:local -ec 'cd /job; /stage/eqy/bin/eqy -j 1 -d proof proof.eqy > console.log 2>&1; python3 /project/physical/soc_sky130hd/check_lec_ports.py proof/gold.il proof/gate.il > ports.log'
echo "$name"
