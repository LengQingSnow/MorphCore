"""Check all live encodings, clock/reset and the complete transition/output cube relations."""
from pathlib import Path
import re
from collections import Counter

from check_helpers import read_tables,chunks

work=Path('/work')
def enc(path):
    tables={}
    for row in path.read_text().splitlines():
        kind,a,b=row.split()
        if kind=='.fsm':
            assert a=='morphcore_soc'
            name=b; tables[name]={}
        elif kind=='.map':
            tables[name][a]=b
        else: raise ValueError(kind)
    return tables
mapping=enc(work/'exact/recoding.txt')
assert mapping==enc(work/'fsm-inspect.enc')
actual=[]
before=read_tables(work/'fsm-before.dump'); after=read_tables(work/'fsm-after.dump')
assert len(before)==32 and before.keys()==after.keys()==mapping.keys()
for name,(base,pins) in sorted(before.items()):
    gate,newpins=after[name]
    assert pins==newpins
    assert {k:v for k,v in base.items() if k not in ('STATE_BITS','STATE_TABLE')}=={k:v for k,v in gate.items() if k not in ('STATE_BITS','STATE_TABLE')}
    n=int(base['STATE_NUM']); trs=int(base['TRANS_NUM']); rst=-1 if base['STATE_RST']=="32'"+'1'*32 else int(base['STATE_RST'])
    old_state=chunks(base['STATE_TABLE'],n,int(base['STATE_BITS']))
    new_state=chunks(gate['STATE_TABLE'],n,int(gate['STATE_BITS']))
    assert dict(zip(old_state,new_state))==mapping[name] and len(set(old_state))==len(set(new_state))==n
    assert -1<=rst<n and all(bits.count('1')==1 and not(set(bits)-set('1-0')) for bits in new_state)
    transition_bits=int(base['CTRL_IN_WIDTH'])+int(base['CTRL_OUT_WIDTH'])+2*int(base['STATE_NUM_LOG2'])
    assert len(chunks(base['TRANS_TABLE'],trs,transition_bits))==trs
    actual.append((n,trs))
    reset = 'undefined on both sides' if rst==-1 else f'{old_state[rst]}->{new_state[rst]}'
    print(f'{name} states={n} cubes={trs} reset={reset}')
print(f'PASS {len(actual)} FSMs, {sum(a for a,b in actual)} state encodings and {sum(b for a,b in actual)} transition/output cubes, with identical all-conditions relation and clock/reset wiring')
