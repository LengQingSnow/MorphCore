"""Exhaustive verification of the implemented binary and one-hot state machines."""
import json,operator,sys
from functools import reduce
from pathlib import Path
import check_helpers as h

work=Path(sys.argv[1])
tables=[h.read_tables(work/(s+'.dump')) for s in ['fsm-before','fsm-after']]
mapped=json.loads((work/'fsm-map/mapped.json').read_text())['modules']
total=0; excluded=0
for index,name in enumerate(sorted(tables[0])):
    for variant,table in zip(['bin','hot'],tables):
        p,_=table[name]
        size=int(p['STATE_NUM']); n=int(p['CTRL_IN_WIDTH']); ow=int(p['CTRL_OUT_WIDTH']); sw=int(p['STATE_NUM_LOG2'])
        enc=[int(code.replace('-','0'),2) for code in h.chunks(p['STATE_TABLE'],size,int(p['STATE_BITS']))]
        model=mapped[f'{variant}{index}']
        regs=[c for c in model['cells'].values() if c['type'] in ('$dff','$adff')]
        assert len(regs)==1
        reg=regs[0]
        assert reg['connections']['CLK']==model['ports']['clk']['bits']
        assert reg['parameters']['CLK_POLARITY']==p['CLK_POLARITY'].split("'")[-1]
        if reg['type']=='$adff':
            assert reg['connections']['ARST']==model['ports']['rst']['bits']
            assert int(reg['parameters']['ARST_VALUE'],2)==enc[int(p['STATE_RST'])]
            assert reg['parameters']['ARST_POLARITY']==p['ARST_POLARITY'].split("'")[-1]
        # Truth-table bit i carries control input vector i.
        rows=1<<n; mask=(1<<rows)-1
        inputs=[(mask//((1<<(2<<i))-1))*(((1<<(1<<i))-1)<<(1<<i)) for i in range(n)]
        pattern=lambda bits: reduce(operator.and_,((inputs[j] if bit=='1' else mask^inputs[j]) for j,bit in enumerate(reversed(bits)) if bit!='-'),mask)
        transitions=[[] for _ in enc]
        for raw in h.chunks(p['TRANS_TABLE'],int(p['TRANS_NUM']),n+ow+2*sw):
            orig=int(raw[:sw],2); vec=raw[sw:sw+n]; dest=int(raw[sw+n:2*sw+n],2)
            transitions[orig].append((pattern(vec),dest,raw[2*sw+n:]))
        combines=[c for c in model['cells'].values() if c['type'] not in ('$dff','$adff')]
        counted=0
        for si,code in enumerate(enc):
            sig={'0':0,'1':mask,'x':0}
            sig.update(zip(model['ports']['inp']['bits'],inputs))
            sig.update(zip(reg['connections']['Q'],[mask if (code>>j)&1 else 0 for j in range(len(reg['connections']['Q']))]))
            pending=combines[:]
            while pending:
                other=[]
                for cell in pending:
                    c=cell['connections']; ty=cell['type']
                    if any(bit not in sig for k,vec in c.items() if k!='Y' for bit in vec):
                        other.append(cell); continue
                    vec=lambda pin:[sig[bit] for bit in c[pin]]
                    a=vec('A'); b=vec('B') if 'B' in c else []; y=c['Y']
                    if ty=='$and': r=[a[0]&b[0]]
                    elif ty=='$eq': r=[reduce(operator.and_,(mask^(x^z) for x,z in zip(a,b)),mask)]
                    elif ty=='$reduce_or': r=[reduce(operator.or_,a,0)]
                    elif ty in ('$not','$logic_not'): r=[mask^reduce(operator.or_,a,0)]
                    elif ty in ('$pmux','$mux'):
                        sel=vec('S'); anysel=reduce(operator.or_,sel,0)
                        r=[(a[j] & (mask^anysel)) | reduce(operator.or_,(s & b[k*len(y)+j] for k,s in enumerate(sel)),0) for j in range(len(y))]
                    else: raise ValueError(ty)
                    assert len(y)==len(r); sig.update(zip(y,r))
                assert len(other)<len(pending)
                pending=other
            union=0; conflict=0
            for idx,(cube,dest,out) in enumerate(transitions[si]):
                union|=cube
                for other,dest2,out2 in transitions[si][:idx]:
                    if dest!=dest2 or any(a!=b and a in '01' and b in '01' for a,b in zip(out,out2)):
                        conflict |= cube&other
            defined=union & (mask^conflict)
            counted+=defined.bit_count()
            for cube,dest,out in transitions[si]:
                cube &= defined
                for j,bit in enumerate(reg['connections']['D']):
                    want=mask if enc[dest]>>j&1 else 0
                    assert not((sig[bit]^want)&cube),(name,variant,si,'next',j)
                for j,val in enumerate(reversed(out)):
                    if val not in '01': continue
                    bit=model['ports']['out']['bits'][j]
                    assert not((sig[bit]^(mask if val=='1' else 0))&cube),(name,variant,si,'out',j)
        if variant=='hot': total+=counted; excluded+=len(enc)*rows-counted
    print(f'{name} {size} states x {rows} control inputs, {counted} unambiguous cases')
print(f'PASS binary and one-hot circuits match the independently interpreted transition/output table on {total} uniquely specified state/input pairs per encoding; {excluded} abstract combinations outside those checks')
