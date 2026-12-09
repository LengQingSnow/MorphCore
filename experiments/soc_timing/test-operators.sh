#!/usr/bin/env bash
# Optional isolated replacements for timing closure; retain command/conv golden checks.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
project=$(cd "$here/../.." && pwd)
candidate=${1:-"$here/rtl"}
out=${2:-"$here/results"}
mkdir -p "$out"
cd "$project/agents/siliconcrew"
py=${SILICONCREW_PYTHON:-$HOME/.local/share/morphcore/siliconcrew-codex-0.172.0/bin/python}
PYTHONDONTWRITEBYTECODE=1 "$py" - "$project" "$candidate" "$out" <<'PY'
import re, sys, subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from src.tools.run_simulation import run_simulation
root, candidate, out = map(Path, sys.argv[1:])
original = root/'experiments/sram22_array_int8'
probe = root/'experiments/sram22_1k_finish'
files = [probe/'macro/sram22_256x32m4w8.v',probe/'sram22_probe.sv',
    root/'experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv',
    root/'rtl/processing_element/morphcore_mac.sv',root/'rtl/pe_array/morphcore_array.sv',
    root/'rtl/pe_array/morphcore_array_4x4.sv']
if (candidate/'sram22_probe.sv').is_file():
    files[1] = candidate/'sram22_probe.sv'
for name in ('morphcore_sram_feeder morphcore_sram_int8_k2_direct morphcore_sram_mmio morphcore_dma '
             'morphcore_gemm_scheduler morphcore_npu_gemm morphcore_argmax morphcore_requant morphcore_npu_post '
             'morphcore_conv_fetch morphcore_pool2d morphcore_npu_conv morphcore_npu_command').split():
    path=candidate/(name+'.sv')
    files.append(path if path.exists() else original/(name+'.sv'))
for kind, board, marker in [('conv','tb_morphcore_npu_conv','MORPHCORE_CNN_RTL_PASSED'),
                            ('command','tb_morphcore_npu_command','MORPHCORE_COMMAND_RTL_PASSED')]:
    log=out/(kind+'.log')
    with TemporaryDirectory() as temp:
        result=run_simulation(verilog_files=list(map(str,files+[original/(board+'.sv')])),
            top_module=board,cwd=temp,timeout=120,pass_marker=marker,log_path=str(log))
        if result['status']!='test_passed':
            raise SystemExit(result['stderr_tail'] or result['stdout_tail'] or str(result))
    subprocess.run([sys.executable,'-B',str(original/('verify_'+kind+'.py')),str(log)],check=True)
PY
