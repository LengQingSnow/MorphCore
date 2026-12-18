"""Compare each placed, powered instance and its connections to the supplied GL Verilog.
Parser for the named connections and bus concatenations emitted by OpenROAD.
Reject any other expression. Uses only Python's standard library.
"""
from collections import Counter
from pathlib import Path
import gzip, hashlib, json, re, sys
CORE="morphcore_soc"
FRAME="openframe_project_wrapper"
RAM="sram22_256x32m4w8"
DRIVER="morph_leaf_x32"
def check(cond, *msg):
    if not cond: raise ValueError(msg)
def sha(p):
    z=hashlib.sha256()
    with open(p,'rb') as f:
        for b in iter(lambda:f.read(1<<20),b''): z.update(b)
    return z.hexdigest()
def ident(a):
    u=a.strip().removeprefix('\\').replace('\\[','[').replace('\\]',']')
    check(re.fullmatch(r"[a-zA-Z0-9_$\.\[\]/:-]*",u),a)
    return u
def bind(master,ins,p):
    z={}
    while p:
        m=re.match(r'\s*\.(\w+)\s*\(([^()]*)\)\s*(,|$)',p)
        check(m,"instance",ins,p[:150])
        pin,net,comma=m.groups()
        net=net.strip()
        if net.startswith('{'):
            check(net.endswith('}'),net)
            vals=[ident(x) for x in net[1:-1].split(',')]
            n={RAM:{'addr':8,'din':32,'dout':32,'wmask':4},CORE:{'gpio_i':8,'gpio_o':8}}[master][pin]
            check(len(vals)==n and all(vals),master,pin,vals)
            pairs=[(pin+'['+str(i)+']',a) for i,a in enumerate(reversed(vals))]
        else:pairs=[(pin,ident(net))]
        for k,v in pairs:
            check(k not in z,ins,k)
            z[k]=v
        p=p[m.end():]
        check(bool(comma)==bool(p),p)
    return z

def gl_index(path,top):
    text=path.read_text(encoding="utf8").strip()
    lines=text.split(';')
    check(lines.pop().strip()=='endmodule' and lines.pop(0).startswith('module '+top+' ('),top)
    cells={};ports={};drivers={}
    sig=re.compile(r'(\w+)\s+(\S+)\s*\((.*)\)',re.S)
    for a in lines:
        a=a.strip()
        if a.startswith("wire "):continue
        if a.startswith("assign "):
            m=re.fullmatch(r'assign (\S+) = (\S+)',a)
            check(m and m[1] not in drivers,a)
            drivers[ident(m[1])]=ident(m[2])
            continue
        if a.startswith(("input ","output ","inout ")):
            m=re.fullmatch(r'(?:inout|input|output) (?:\[(\d+):0\] )?(\w+)',a)
            check(m,a)
            names=([m[2]+'['+str(i)+']' for i in range(int(m[1])+1)] if m[1] else [m[2]])
            for n in names:
                check(n not in ports,n)
                ports[n]=n
            continue
        m=sig.fullmatch(a)
        check(m,a[:150])
        master,ins,pp=m.groups()
        ins=ident(ins)
        check(ins not in cells,ins)
        cells[ins]=(master,bind(master,ins,pp))
    for k,v in drivers.items():
        check(k in ports and v in ports and v not in drivers,k,v)
        ports[k]=v
    return cells,ports,drivers
def rows(path):
    with gzip.open(path,'rt',encoding="utf8") as f:
        for ln in f:yield ln.rstrip('\r\n').split('\t')
def group(path):
    prev=None;pins={}
    for k,*a in rows(path):
        if k=='CELL':
            if prev:yield prev,pins
            prev=a;pins={}
        elif k=='PIN':
            check(a[0] not in pins,a)
            pins[a[0]]=ident(a[1])
        else:
            check(prev is None and k in ('TOP','PORT'),k)
            yield [k]+a,None
    if prev:yield prev,pins
def audit(p,out,top):
    v=p/'verilog/gl'/(top+'.v')
    odb=p/'odb'/(top+'.odb')
    path=out/(top+'.expected.gz')
    cells,ports,aliases=gl_index(v,top)
    cnt=Counter();terms=missing=portcnt=0
    samples=[]
    first=True
    for z,pins in group(path):
        if first:
            check(z==['TOP',top,'1000'],z)
            first=False
            continue
        if z[0]=='PORT':
            check(ports.pop(ident(z[1]))==ident(z[2]),z)
            portcnt+=1
        else:
            name=ident(z[0]);master=z[1]
            check(name in cells,'missing GL cell',name)
            typ,nets=cells.pop(name)
            check(typ==master and set(nets)<=set(pins),z,typ,set(nets)-set(pins))
            cnt[typ]+=1
            for n,net in pins.items():
                terms+=1
                actual=nets.get(n,'')
                if not net: missing+=1
                if actual!=net and len(samples)<10:samples.append([name,n,actual,net])
    check(not first and len(cells)==len(ports)==0,top,len(cells),len(ports))
    check(not samples,'gate netlist vs ODB',top,samples)
    return dict(top=top,instances=sum(cnt.values()),master_count=len(cnt),masters=cnt,
                terminals=terms,unconnected=missing,external=portcnt,assigns=len(aliases),
                gl_sha256=sha(v),odb_sha256=sha(odb),tsv_sha256=sha(path),passed=True)
if __name__=='__main__':
    p,out,dest=map(Path,sys.argv[1:])
    data={}
    for top in (FRAME,CORE):
        r=audit(p,out,top)
        data[top]=r
        print(top,r['external'],r['instances'],r['terminals'],r['unconnected'],'pin map PASS',flush=True)
    dest.write_text(json.dumps(data,sort_keys=True,indent=2)+'\n',encoding="utf8")
