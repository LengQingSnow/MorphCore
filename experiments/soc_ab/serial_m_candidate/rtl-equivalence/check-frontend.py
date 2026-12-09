"""Bind the independently translated and physically used canonical RTLIL to the frozen HDL."""
from hashlib import sha256
from pathlib import Path
import sys
root,audit=map(Path,sys.argv[1:])
variant='serial_m_rim_north_10ns'; rel=Path('results/sky130hd/morphcore_soc')/variant/'1_synth.rtlil'
source=root/'experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v'
physical=root/'physical/soc_sky130hd/artifacts'/rel
assert sha256(source.read_bytes()).hexdigest()=='ed187047daf34701099e1d033d683a9f09d7ba119608857de77bd4454e599ef5'
a=sha256(physical.read_bytes()).hexdigest();b=sha256((audit/rel).read_bytes()).hexdigest()
assert a==b=='6c77b92357d61827cd42b3553df56fc0ce1fecc12803fc5644b35f62cae41f9b'
print('Frozen Verilog: '+sha256(source.read_bytes()).hexdigest())
print('Physical frontend: '+a)
print('Independent build frontend: '+b)
print('PASS elaboration artifact byte-identical (identity, not an independent test of parser semantics).')
