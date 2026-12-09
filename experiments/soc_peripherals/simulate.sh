#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cd "$root/agents/siliconcrew"
py=${SILICONCREW_PYTHON:-$HOME/.local/share/morphcore/siliconcrew-codex-0.172.0/bin/python}
mkdir -p "$here/results"
PYTHONPATH=. PYTHONDONTWRITEBYTECODE=1 "$py" - "$here" "$root" <<'PY'
from pathlib import Path
from tempfile import TemporaryDirectory
from src.tools.run_simulation import run_simulation
import sys
here,root=map(Path,sys.argv[1:])
with TemporaryDirectory() as work:
    r=run_simulation(verilog_files=[str(root/'rtl/soc/morphcore_map_pkg.sv'),str(root/'rtl/peripherals/morphcore_peripherals.sv'),
                                    str(here/'tb_peripherals.sv')],
                     top_module='tb_peripherals',cwd=work,timeout=90,
                     pass_marker='MORPHCORE_PERIPHERALS_PASS',log_path=str(here/'results/siliconcrew.log'))
if r['status'] != 'test_passed':
    raise SystemExit(f"{r['status']} {r.get('stderr_tail')} {r.get('stdout_tail')}")
print(r['status'],r['stdout_tail'])
PY
