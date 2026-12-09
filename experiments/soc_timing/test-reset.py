"""Run the bank/scratch reset-edge regression using SiliconCrew's simulator."""
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
here=Path(__file__).resolve().parent
root=here.parents[1]
sys.path.insert(0,str(root/'agents/siliconcrew'))
from src.tools.run_simulation import run_simulation
paths=[root/'rtl/soc/morphcore_map_pkg.sv',
       root/'experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v',
       here/'rtl/morphcore_soc_memory.sv',here/'rtl/sram22_probe.sv',here/'tb_reset_at_write.sv']
with TemporaryDirectory() as temp:
    result=run_simulation(verilog_files=list(map(str,paths)),top_module='tb_reset_at_write',
        cwd=temp,timeout=60,pass_marker='PASS_RESET_WRITE',log_path=str(here/'reset-at-write.log'))
if result['status']!='test_passed':
    raise SystemExit(result['stderr_tail'] or result['stdout_tail'] or str(result))
print('PASS both memories cancel a write on reset and accept a later write')
