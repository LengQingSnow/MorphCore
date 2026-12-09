"""Independent Python integer golden model and SiliconCrew/Icarus protocol checks."""
from pathlib import Path
import random
import sys
from tempfile import TemporaryDirectory

here = Path(__file__).resolve().parent
root = here.parents[1]
pe = root / "experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl"
rtl = root / "rtl/npu/precision_dot_mmio.sv"
results = here / "results"
results.mkdir(exist_ok=True)
rng = random.Random(0x381)
lines = []

def signed(x, width):
    x &= (1 << width) - 1
    return x - (1 << width) if x & (1 << (width - 1)) else x

def product(mode, a, b):
    if mode == 0:
        return sum(signed(a >> shift, 4)*signed(b >> shift, 4) for shift in range(0,16,4))
    width = (8,16)[mode-1]
    return signed(a,width)*signed(b,width)

for mode in range(3):
    lines.append(f'configure({mode});')
    # Repeated INT16 extrema exercise carry into the high 32 bits, and negative sign extension.
    args = [(0x8000,0x8000)] * 9 + [(0x8000,0x7fff)] * 24
    args += [(a,b) for a in (0x8888,0x7777,0x8080,0xff,0x8000,0x7fff,0xffff,0)
                    for b in (0x8888,0x7777,0x80,0x7f,0x8000,0xffff,1,0)]
    args += [(rng.randrange(65536),rng.randrange(65536)) for _ in range(96)]
    total=0
    for n,(a,b) in enumerate(args):
        total += product(mode,a,b)
        lines.append(f"send_term(32'h{b:04x}{a:04x},64'h{total & ((1<<64)-1):016x},{int(n==0)});")
    lines.append(f'$display("WORKLOAD mode={mode} terms=%0d cycles=%0d",n,cycles-start_cycle);')

testbench = (here/'tb_precision.sv').read_text().replace('// GENERATED_VECTORS','\n'.join(lines))
if len(sys.argv) == 3 and sys.argv[1] == 'emit':
    Path(sys.argv[2]).write_text(testbench)
    raise SystemExit(0)
from src.tools.run_simulation import run_simulation
for variant in ("original","eval6"):
    with TemporaryDirectory() as tmp:
        tb = Path(tmp)/'tb_precision.sv'
        tb.write_text(testbench)
        r = run_simulation(verilog_files=list(map(str,[pe/(variant+'.sv'),rtl,tb])),
            top_module='tb_precision', cwd=tmp, timeout=120, pass_marker='PRECISION_TB_PASS',
            log_path=str(results/(variant+'-siliconcrew.log')))
        print(variant,r['status'])
        if r['status']!='test_passed':
            raise SystemExit(r.get('stderr_tail','')+r.get('stdout_tail',''))
