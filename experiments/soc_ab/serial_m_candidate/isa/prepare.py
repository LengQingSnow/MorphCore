"""Build only the release CPU and attach test memory without rewriting any CPU module."""
import hashlib
from pathlib import Path
import sys

here = Path(__file__).resolve().parent
release = here.parent/'generated/morphcore_soc.v'
text = release.read_bytes()
assert hashlib.sha256(text).hexdigest() == 'ed187047daf34701099e1d033d683a9f09d7ba119608857de77bd4454e599ef5'
soc = text.decode().split('module morphcore_soc (')[-1]
begin = soc.index('\tlocalparam [31:0] ibex_pkg_IC_NUM_WAYS = 2;')
end = soc.index('\n\t);\nendmodule',begin)+len('\n\t);')
original = soc[begin:end]
assert original.count('ibex_top #(')==1 and '.RV32M(32\'sd1)' in original and '.WritebackStage(1\'b1)' in original
work = Path(sys.argv[1])
(work/'isa_soc.sv').write_text((here/'memory.sv.in').read_text()+'\n'+original+'\nendmodule\n')
print(f'CPU instance copied unchanged from release; SHA256 {hashlib.sha256(original.encode()).hexdigest()}')
