#!/usr/bin/env bash
# Lower the source into generic Boolean operators, with storage in the target library.
# ABC technology mapping and physical optimization remain outside this reference.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
variant=${1:?implemented variant}
rtl=$(realpath -e "${2:?its exact source Verilog}")
[[ "$variant" =~ ^[A-Za-z0-9_]+$ && "$rtl" == "$root/"* ]]
pdk="$HOME/.local/share/morphcore/orfs_flow/flow/platforms"
mode=${3:-raw}
[[ "$mode" == raw || "$mode" == audited-abc ]]
out="$here/evidence/$variant/generic-reference-$mode-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
sha256sum "$rtl" "$here/artifacts/results/sky130hd/morphcore_soc/$variant/1_synth.v" > "$out/inputs.sha256"
cat > "$out/reference.ys" <<'YS'
read_verilog -lib /macro.v
read_liberty -lib /pdk/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_verilog -defer -sv /reference.v
hierarchy -check -top morphcore_soc
synth -noabc -flatten -top morphcore_soc -extra-map /pdk/common/lcu_kogge_stone.v
select -assert-count 13 morphcore_soc/t:sram22_256x32m4w8
rename -wire
opt -purge
techmap -map /pdk/sky130hd/cells_latch_hd.v
dfflibmap -liberty /pdk/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
opt
splitnets
opt_clean -purge
check -assert
write_verilog -noattr /out/reference.v
YS
if [[ "$mode" == audited-abc ]]; then
    python3 - "$out/reference.ys" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
s=p.read_text().replace("rename -wire","abc -nocleanup -showtmp\nopt -fast\nrename -wire")
p.write_text(s)
PY
fi
name="morphcore-generic-ref-$(date +%s)"
docker run -d --network none --name "$name" --memory=800m --memory-swap=1100m --cpus=1.5 \
    -v "$out:/out" -v "$pdk:/pdk:ro" -v "$rtl:/reference.v:ro" \
    -v "$root/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v:/macro.v:ro" \
    -e TMPDIR=/out -w /out --entrypoint /OpenROAD-flow-scripts/tools/install/yosys/bin/yosys morphcore-orfs-agent:local -ql /out/reference.log /out/reference.ys
echo "$name"
