#!/usr/bin/env bash
set -euo pipefail

benchmark=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project=$(cd -- "$benchmark/../../.." && pwd)
metric=${1:-sky130_adp}

exec docker run --rm --pull=never --network none \
  -v "$project:/morphcore:ro" \
  -e SKY130_LIB_PATH=/morphcore/agents/orfs_flow/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib \
  -w /morphcore/agents/rtlscout \
  --entrypoint /bin/bash morphcore-rtlscout:local -c '
    set -euo pipefail
    export PATH="/home/vscode/pyenv_eda/bin:$PATH"
    export PYTHONPATH="/morphcore/agents/rtlscout:/morphcore/agents/rtlscout/deps/spire-hdl"
    bench=/morphcore/experiments/rtl_agent/morphcore_pe_multicycle
    output=$(mktemp -d)
    python -m rtlscout.run_eval "$bench/context/design.sv" \
      --benchmark "$bench" --top-module reconfigurable_pe_multicycle \
      --cost-metric "$1" --save-to "$output"
    python - "$output/result.json" <<'"'"'PY'"'"'
import json
import sys

with open(sys.argv[1]) as stream:
    result = json.load(stream)
if not (result["correctness"]["passed"] and result["cost"]["ok"]):
    sys.exit(1)
PY
  ' rtlscout-eval "$metric"
