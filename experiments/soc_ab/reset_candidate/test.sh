#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
python3 -B "$here/make_candidate.py"
mkdir -p "$here/results"
cd "$root/agents/siliconcrew"
py=${SILICONCREW_PYTHON:-$HOME/.local/share/morphcore/siliconcrew-codex-0.172.0/bin/python}
PYTHONPATH=. PYTHONDONTWRITEBYTECODE=1 "$py" - "$here" "$root" <<'PY'
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from src.tools.run_simulation import run_simulation
here,root=map(Path,sys.argv[1:]); e=root/'experiments/sram22_array_int8'
probe=root/'experiments/sram22_1k_finish'
common=[probe/'macro/sram22_256x32m4w8.v',probe/'sram22_probe.sv',root/'experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv',
root/'rtl/processing_element/morphcore_mac.sv',root/'rtl/pe_array/morphcore_array.sv',root/'rtl/pe_array/morphcore_array_4x4.sv',e/'morphcore_sram_feeder.sv']
for variant,src in [('baseline',e),('candidate',here/'src')]:
  for tb,mod,test in [('original','tb_morphcore_sram_mmio',e/'tb_morphcore_sram_mmio.sv'),('boundary','tb_reset_boundary',here/'src/tb_reset_boundary.sv')]:
    with TemporaryDirectory() as work:
      files=common+[src/'morphcore_sram_int8_k2_direct.sv',src/'morphcore_sram_mmio.sv',test]
      log=here/'results'/f'{variant}-{tb}.log'
      r=run_simulation(verilog_files=list(map(str,files)),top_module=mod,cwd=work,timeout=90,
                       pass_marker='MORPHCORE_MMIO_RTL_PASSED',log_path=str(log))
      if r['status']!='test_passed': raise SystemExit((r['status'],r.get('stdout_tail'),r.get('stderr_tail')))
      print(variant,tb,r['status'])
PY
for name in baseline-original baseline-boundary candidate-original candidate-boundary; do
  python3 -B "$root/experiments/sram22_array_int8/verify_mmio.py" "$here/results/$name.log" > "$here/results/$name-golden.log"
done
grep -h '^MORPHCORE_RESET_BOUNDARY_PASS' "$here/results/"*-boundary.log
