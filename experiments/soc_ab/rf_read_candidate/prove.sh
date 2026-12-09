#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
tmp=${RF_AB_WORK:-$HOME/projects/morphcore-rf-read-compare}
if [[ ! -s $tmp/baseline.v || ! -s $tmp/candidate.v ]]; then bash "$here/run.sh" prep; fi
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$tmp/baseline.v" "$tmp/candidate.v" "$work/"
# Mutate exactly one real output bit of read port A; this must produce a failing partition.
python3 - "$work" <<'PY'
from pathlib import Path
import sys
work=Path(sys.argv[1])
text=(work/'candidate.v').read_text()
old='assign rdata_a_o = value;'
assert text.count(old)==1
(work/'negative.v').write_text(text.replace(old,'assign rdata_a_o = {value[31:1], ~value[0]};'))
PY
for mode in candidate negative; do
 cat > "$work/$mode.eqy" <<EOF
[gold]
read_verilog /work/baseline.v
[gate]
read_verilog /work/$mode.v
[script]
prep -flatten -top ibex_register_file_ff
memory_map
opt -full
check -assert
[strategy sat]
use sat
depth 8
EOF
 set +e
 docker run --rm --pull=never --network none --cpus=1 --memory=1200m \
   -v "$work:/work" -v "$root/physical/soc_sky130hd/tools:/stage:ro" \
   -v /usr/lib/python3/dist-packages/click:/runtime/click:ro -e PYTHONPATH=/runtime \
   -e PATH=/stage/eqy/bin:/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin \
   --user "$(id -u):$(id -g)" --entrypoint /stage/eqy/bin/eqy morphcore-orfs-agent:local \
   -j 1 -d "/work/eqy-$mode" "/work/$mode.eqy" > "$here/results/eqy-$mode.log" 2>&1
 status=$?
 set -e
 if [[ $mode == candidate ]]; then
   [[ $status == 0 ]] && grep -q 'DONE (PASS' "$here/results/eqy-$mode.log" || { tail -24 "$here/results/eqy-$mode.log"; exit 1; }
 else
   [[ $status != 0 ]] && grep -q 'Failed to prove equivalence of partition ibex_register_file_ff.rdata_a_o' "$here/results/eqy-$mode.log" || { tail -24 "$here/results/eqy-$mode.log"; exit 1; }
 fi
 tail -2 "$here/results/eqy-$mode.log"
done
