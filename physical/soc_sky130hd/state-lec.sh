#!/usr/bin/env bash
# Reuse a pair of prepared EQY images, keep clock gating and the negedge SRAM reset in the proof.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
run=$(realpath -e "${1:?compact-lec run directory}")
[[ "$run" == "$here/evidence/"*"/compact-lec/"* ]]
for side in gold gate; do test -s "$run/proof/$side.il"; done
out="$run/state-lec-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
python3 "$here/check_lec_ports.py" "$run/proof/gold.il" "$run/proof/gate.il" > "$out/ports.log"
name="morphcore-state-$(date +%s)"
docker run -d --name "$name" --network none --cpus=2 --memory=3g --memory-swap=4g \
  -v "$here/tools:/stage:ro" -v "$out:/job" -v "$run/proof:/inputs:ro" \
  -v "$here/state-lec.py:/state-lec.py:ro" \
  -v /usr/lib/python3/dist-packages/click:/runtime/click:ro -e PYTHONPATH=/runtime \
  -e PATH=/stage/eqy/bin:/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin \
  --entrypoint bash morphcore-orfs-agent:local -ec '
    set -o pipefail
    cd /job
    sha256sum /inputs/{gold,gate}.il /state-lec.py > inputs.sha256
    for s in gold gate; do
      yosys -ql "$s-json.log" -p "read_rtlil /inputs/$s.il; hierarchy -top morphcore_soc; write_json /tmp/$s.json"
      gzip -1c "/tmp/$s.json" > "/tmp/$s.json.gz"
    done
    python3 /state-lec.py /tmp /job > state-matches.log
    eqy -k -j 1 -d proof proof.eqy > console.log 2>&1
  '
echo "$name"
