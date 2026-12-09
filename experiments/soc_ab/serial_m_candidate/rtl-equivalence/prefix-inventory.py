"""Match architectural storage bit identities and measure which reductions need a relation."""
from pathlib import Path
import json,re,sys
from collections import Counter,defaultdict
p=Path(sys.argv[1])/'prefix'
def inspect(file):
    m=json.loads(file.read_text())['modules']['morphcore_soc']
    st={k:c for k,c in m['cells'].items() if 'dff' in c['type'].lower() or 'latch' in c['type'].lower()}
    alias=defaultdict(list); allalias={}
    q=set()
    for n,c in st.items():
        q.update(bit for bit in c['connections']['Q'] if type(bit) is int)
    for n,net in m['netnames'].items():
        for i,bit in enumerate(net['bits']):
            key=(n,i)
            if bit in q: alias[bit].append(key)
            allalias[key]=bit
    return m,st,q,alias,allalias
a,ast,aq,aa,am=inspect(p/(sys.argv[2] if len(sys.argv)>2 else 'source.json'))
b,bst,bq,ba,bm=inspect(p/'target.json')
print('words',len(ast),len(bst),'q-bits',len(aq),len(bq))
classes=Counter()
unmatched=[]
rev=defaultdict(int)
for bit in aq:
    signals=aa[bit]; targets={bm[a] for a in signals if a in bm}
    candidates=targets & bq; constants={x for x in targets if type(x) is str}
    if len(candidates)==1: classes['unique register']+=1;rev[next(iter(candidates))]+=1
    elif not candidates and len(constants)==1:classes['fixed '+str(next(iter(constants)))]+=1
    elif not targets: classes['missing aliases']+=1;unmatched.append(signals)
    elif len(candidates)>1: classes['several candidate FF']+=1
    else: classes['combinational only']+=1;unmatched.append(signals)
print('source lookup',classes,'target state covered',len(rev),'target without source',len(bq)-len(rev))
print('target unmatched examples',[ba[r][0] for r in sorted(bq-rev.keys())[:24]])
print('source unmatched examples',[next((k for k in row if k[0][0]!='$'),row[0] if row else '?') for row in unmatched[:24]])
