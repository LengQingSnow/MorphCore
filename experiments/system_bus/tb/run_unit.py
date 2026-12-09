from pathlib import Path
import sys
import tempfile
from src.tools.run_simulation import run_simulation

root = Path(sys.argv[1])
here = root / 'experiments/system_bus'
with tempfile.TemporaryDirectory() as work:
    result = run_simulation(
        verilog_files=[str(root / 'rtl/soc/morphcore_system_bus.sv'), str(here / 'tb/tb_bus.sv')],
        top_module='tb_bus', cwd=work, timeout=90, pass_marker='MORPHCORE_BUS_UNIT_PASS',
        log_path=str(here / 'results/siliconcrew.log'))
print('SiliconCrew:', result['status'])
if result['status'] != 'test_passed':
    raise SystemExit(str(result.get('stderr_tail')) + str(result.get('stdout_tail')))
