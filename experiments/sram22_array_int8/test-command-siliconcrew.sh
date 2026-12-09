#!/usr/bin/env bash
set -euo pipefail
experiment=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project=$(cd -- "$experiment/../.." && pwd)
out="$experiment/artifacts_command"
repo="$project/agents/siliconcrew"
py="${SILICONCREW_PYTHON:-$HOME/.local/share/morphcore/siliconcrew-codex-0.172.0/bin/python}"
mkdir -p "$out"
cd "$repo"
PYTHONDONTWRITEBYTECODE=1 "$py" - "$project" "$out" <<'PY'
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from src.tools.run_simulation import run_simulation

p, out = map(Path, sys.argv[1:])
e = p / "experiments/sram22_array_int8"
probe = p / "experiments/sram22_1k_finish"
paths = [
    probe / "macro/sram22_256x32m4w8.v", probe / "sram22_probe.sv",
    p / "experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv",
    p / "rtl/processing_element/morphcore_mac.sv", p / "rtl/pe_array/morphcore_array.sv",
    p / "rtl/pe_array/morphcore_array_4x4.sv",
]
paths += [e / (name + ".sv") for name in [
    "morphcore_sram_feeder", "morphcore_sram_int8_k2_direct", "morphcore_sram_mmio",
    "morphcore_dma", "morphcore_gemm_scheduler", "morphcore_npu_gemm",
    "morphcore_argmax", "morphcore_requant", "morphcore_npu_post",
    "morphcore_conv_fetch", "morphcore_pool2d", "morphcore_npu_conv",
    "morphcore_npu_command", "tb_morphcore_npu_command",
]]
with TemporaryDirectory() as temp:
    result = run_simulation(
        verilog_files=list(map(str, paths)), top_module="tb_morphcore_npu_command",
        cwd=str(temp), timeout=120, pass_marker="MORPHCORE_COMMAND_RTL_PASSED",
        log_path=str(out / "siliconcrew.log"),
    )
print(f"SiliconCrew status={result['status']} marker_found={result['pass_marker_found']}")
if result["status"] != "test_passed":
    print(result["stderr_tail"] or result["stdout_tail"])
    raise SystemExit(1)
PY
python3 -B "$experiment/verify_command.py" "$out/siliconcrew.log" | tee -a "$out/siliconcrew.log"
