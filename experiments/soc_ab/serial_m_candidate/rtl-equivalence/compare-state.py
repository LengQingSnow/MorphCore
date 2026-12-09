"""Inventory exact frozen pre- and post-FSM designs and match state by public aliases."""
from pathlib import Path
from collections import Counter,defaultdict
import json
import os
w=Path(os.environ.get('MORPH_LEC_WORK','/work'))

def inspect(side):
    design=json.loads((w/f'fsm-rtl-{side}.json').read_text())
    m=design['modules']['morphcore_soc']
    state={k:c for k,c in m['cells'].items() if 'dff' in c['type'] or 'latch' in c['type']}
    aliases=defaultdict(list)
    for n,net in m['netnames'].items():
        for i,b in enumerate(net['bits']):
            if type(b) is int: aliases[b].append((n,i))
    print(side,len(m['cells']),len(state),Counter(c['type'] for c in state.values()))
    return m,state,aliases
b,bs,ba=inspect('before'); a,ast,aa=inspect('after')
print('removed:',len(bs.keys()-ast.keys()),'added:',len(ast.keys()-bs.keys()))
for side,st,aliases,names in [('before',bs,ba,bs.keys()-ast.keys()),('after',ast,aa,ast.keys()-bs.keys())]:
    for n in sorted(names)[:4]:
        print(side,n,st[n]['connections']['Q'],[aliases[q][:2] for q in st[n]['connections']['Q']])
