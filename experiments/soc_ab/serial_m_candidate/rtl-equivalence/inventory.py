"""Inventory storage boundaries in the actual anchored snapshots."""
from pathlib import Path
import re
from collections import Counter
before=Path('/work/exact/before-dff.il').read_text()
after=Path('/work/exact/reference.v').read_text()
gold=dict((name.lstrip('\\'),kind) for kind,name in re.findall(r'^  cell (\$_[A-Z0-9_]+) (\S+)$',before,re.M) if 'DFF' in kind or 'LATCH' in kind)
gate=dict((name.lstrip('\\'),kind) for kind,name in re.findall(r'^\s*(sky130_fd_sc_hd__\w+)\s+(\S+)\s+\(',after,re.M) if re.match(r'sky130_fd_sc_hd__(?:s?df|edf|dl[rxst]|dlc|edl)',kind))
if __name__=='__main__':
 print(len(gold),len(gate),'matched names',len(gold.keys()&gate.keys()), 'missing',list(sorted(gold.keys()-gate.keys()))[:3], 'extra',list(sorted(gate.keys()-gold.keys()))[:3])
 for k,n in Counter((gold[i],gate[i]) for i in gold.keys()&gate.keys()).most_common(): print(*k,n)
