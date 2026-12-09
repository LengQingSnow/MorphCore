"""One-step sequential CEC across independently normalized generic logic and the real ABC result."""
import sys,json,re,os,itertools,subprocess
from collections import defaultdict,Counter
from pathlib import Path

base=Path(sys.argv[1])/'prefix'; work=base/'cec';work.mkdir(exist_ok=True)
ms=[json.loads((base/f'{s}.json').read_text())['modules']['morphcore_soc'] for s in ['full','target']]
qinfo=[]; aliases=[]; tables=[]
for m in ms:
    ff={c['connections']['Q'][0]:(n,c) for n,c in m['cells'].items() if 'DFF' in c['type'] or 'LATCH' in c['type']}
    names=defaultdict(list); lookup={}
    for n,net in m['netnames'].items():
        for i,b in enumerate(net['bits']):
            lookup[n,i]=b
            if b in ff:names[b].append((n,i))
    qinfo.append(ff); aliases.append(names); tables.append(lookup)
qa,qb=qinfo
mapping={};method=Counter()
for a,an in aliases[0].items():
    cand={tables[1][key] for key in an if key in tables[1]};qs=cand & qb.keys()
    if len(qs)==1: target=qs.pop();why='direct state'
    elif cand=={'0'}:target='0';why='explicit constant'
    else:
        assert not cand,(a,an,cand)
        # A possible repeated-PE relationship is merely the proposed relation; its next value is checked below.
        peers=set()
        for name,i in an:
            if not re.search(r'g_cell\[\d+\]',name):continue
            for replica in range(16):
                other=re.sub(r'g_cell\[\d+\]',f'g_cell[{replica}]',name)
                if (other,i) in tables[1]:peers.add(tables[1][other,i])
        assert len(peers)==1 and peers<=qb.keys(),(an,peers)
        target=peers.pop();why='replicated PE control'
    mapping[a]=target;method[why]+=1
assert mapping.keys()==qa.keys() and set(mapping.values())-{'0'}==qb.keys()
print('State relation',dict(method),'target unique',len(qb),flush=True)
target_order=sorted(qb,key=lambda x:qb[x][0]); qi={bit:i for i,bit in enumerate(target_order)}
source_order=sorted(qa,key=lambda x:qa[x][0])
print('Storage inventory',*[dict(Counter(c['type'] for n,c in t.values())) for t in qinfo],sep='\n',flush=True)
pins=[]
for m in ms:
    pp={n:(v['direction'],v['bits']) for n,v in m['ports'].items()}
    mac=[(n,c) for n,c in m['cells'].items() if c['type']=='sram22_256x32m4w8'];assert len(mac)==13
    for n,c in mac:
        for k,d in c['port_directions'].items():
            pp[n+'.'+k]=('input' if d=='output' else 'output',c['connections'][k])
    pins.append(pp)
assert {n:(d,len(b)) for n,(d,b) in pins[0].items()}=={n:(d,len(b)) for n,(d,b) in pins[1].items()}
pi=[(n,i) for n,(d,bb) in sorted(pins[0].items()) if d=='input' for i in range(len(bb))]
po=[(n,i) for n,(d,bb) in sorted(pins[0].items()) if d=='output' for i in range(len(bb))]
ops={'NOT':['0'],'BUF':['1'],'AND':['11'],'NAND':['0-','-0'],'ANDNOT':['10'],'OR':['1-','-1'],'NOR':['00'],'ORNOT':['1-','-0'],'XOR':['10','01'],'XNOR':['00','11'],'MUX':['1-0','-11']}
def sig(bit):return 'n'+str(bit) if type(bit) is int else {'0':'k0','1':'k1','x':'k0'}[bit]
def storage(ty,p):
    code=ty[2:-1];fam,arg=code.split('_')
    active=lambda x,pol:p[x] if pol=='P' else not p[x]
    q=p['Q']; val=p['D']
    if fam=='DLATCH':
        d=val if active('E',arg[0]) else q
        return (0,d,d)
    en='E' in fam;rst=len(arg)>(2 if en else 1)
    if fam=='SDFFCE':
        edge=(int(arg[2]) if active('R',arg[1]) else val) if active('E',arg[-1]) else q
    else:
        edge=val if not en or active('E',arg[-1]) else q
        if rst and active('R',arg[1]):edge=int(arg[2])
    held=int(arg[2]) if rst and not fam.startswith('S') and active('R',arg[1]) else q
    return active('C',arg[0]),edge,held

outputs=[f'p{i}' for i in range(len(po))]+[f'f{i}_{k}' for i,a in enumerate(source_order) for k in ([1,2] if mapping[a]=='0' else [0,1,2])]
for j,(side,m) in enumerate(zip(['gold','gate'],ms)):
    bits=qinfo[j]; pp=pins[j]; drives=set()
    with (work/f'{side}.blif').open('w') as f:
        def wire(x,y):f.write(f'.names {x} {y}\n1 1\n')
        def bind(x,y):
            assert y not in drives and type(y) is int,('duplicate PI driver',y);drives.add(y);wire(x,sig(y))
        f.write('.model top\n.inputs '+' '.join([f'i{k}' for k in range(len(pi))]+[f'q{k}' for k in range(len(qb))])+'\n.outputs '+' '.join(outputs)+'\n.names k0\n.names k1\n1\n')
        for k,(n,i) in enumerate(pi):bind(f'i{k}',pp[n][1][i])
        for q in bits:
            to=mapping[q] if j==0 else q;bind('k0' if to=='0' else f'q{qi[to]}',q)
        for n,c in m['cells'].items():
            ty=c['type']
            if 'DFF' in ty or 'LATCH' in ty or ty=='sram22_256x32m4w8' or ty=='$scopeinfo':continue
            op=ty[2:-1];con=c['connections']; ins='ABS' if op=='MUX' else ('A' if op in ('NOT','BUF') else 'AB')
            assert op in ops and set(con)==set(ins+'Y'),(ty,n,con)
            f.write('.names '+' '.join(sig(con[pin][0]) for pin in ins)+' '+sig(con['Y'][0])+'\n')
            for term in ops[op]:f.write(term+' 1\n')
        for k,(n,i) in enumerate(po):wire(sig(pp[n][1][i]),f'p{k}')
        for q,(n,c) in bits.items():
            ty=c['type'];con=c['connections']; order=sorted(con)
            table=[(vals,storage(ty,dict(zip(order,vals)))) for vals in itertools.product((0,1),repeat=len(order))]
            for k in range(3):
                if not any(res[k] for row,res in table):
                    wire('k0',f'edge{q}_{k}'); continue
                f.write('.names '+' '.join(sig(con[t][0]) for t in order)+f' edge{q}_{k}\n')
                for row,res in table:
                    if res[k]:f.write(''.join(map(str,row))+' 1\n')
        for k,qa_bit in enumerate(source_order):
            tb=mapping[qa_bit]
            for s in ([1,2] if tb=='0' else [0,1,2]):
                if j==0:src=f'edge{qa_bit}_{s}'
                elif tb=='0':src='k0'
                else:src=f'edge{tb}_{s}'
                wire(src,f'f{k}_{s}')
        f.write('.end\n')
print('Inputs:',len(pi)+len(qb),'outputs:',len(outputs),flush=True)
proc=subprocess.run(['yosys-abc','-c',f'cec -T 360 {work}/gold.blif {work}/gate.blif'],capture_output=True,text=True)
(work/'cec.log').write_text(proc.stdout)
print('\n'.join(line for line in proc.stdout.splitlines() if line.startswith(('Networks','Verification failed','Output ')))[:1200],flush=True)
for idx,k in re.findall(r'Output f(\d+)_(\d+):',proc.stdout):
    q=source_order[int(idx)]; print('source',qa[q][0], 'target',qb[mapping[q]][0] if mapping[q]!='0' else 'constant zero','property',k)
assert 'Networks are equivalent.' in proc.stdout and proc.returncode==0
