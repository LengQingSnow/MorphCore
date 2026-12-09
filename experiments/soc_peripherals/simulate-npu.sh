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
e=root/'experiments/sram22_array_int8'
probe=root/'experiments/sram22_1k_finish'
common=[probe/'macro/sram22_256x32m4w8.v',probe/'sram22_probe.sv',
        root/'experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv',
        root/'rtl/processing_element/morphcore_mac.sv',root/'rtl/pe_array/morphcore_array.sv',
        root/'rtl/pe_array/morphcore_array_4x4.sv']
common += [e/(n+'.sv') for n in (
    'morphcore_sram_feeder morphcore_sram_int8_k2_direct morphcore_sram_mmio morphcore_dma '
    'morphcore_gemm_scheduler morphcore_npu_gemm morphcore_argmax morphcore_requant morphcore_npu_post '
    'morphcore_conv_fetch morphcore_pool2d morphcore_npu_conv morphcore_npu_command').split()]
for top,marker,extra,log in [
    ('tb_npu_device','MORPHCORE_NPU_DEVICE_PASS',[root/'rtl/soc/morphcore_map_pkg.sv',
      root/'rtl/npu/precision_dot_mmio.sv',root/'rtl/soc/morphcore_npu_device.sv',
      here/'tb_npu_device.sv'],'npu-device.log'),
    ('tb_morphcore_npu_command','MORPHCORE_COMMAND_RTL_PASSED',
     [e/'tb_morphcore_npu_command.sv'],'command-regression.log')]:
    with TemporaryDirectory() as work:
        r=run_simulation(verilog_files=list(map(str,common+extra)),top_module=top,cwd=work,
                         timeout=120,pass_marker=marker,log_path=str(here/'results'/log))
    if r['status']!='test_passed':
        raise SystemExit(f"{r['status']} {r.get('stderr_tail')} {r.get('stdout_tail')}")
    print(top,r['status'])
PY
python3 -B "$root/experiments/sram22_array_int8/verify_command.py" "$here/results/command-regression.log" | tee "$here/results/command-golden.log"
