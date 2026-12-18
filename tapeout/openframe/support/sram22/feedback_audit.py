"""Independently account for Magic terminal messages with the 4-port SPICE reference."""
import gzip, hashlib, json, re
from pathlib import Path
from collections import Counter
from decimal import Decimal
V=Path(__file__).resolve().parent
P=V.parents[1]
TOP='sram22_256x32m4w8'
reference=P/'spi/lvs'/(TOP+'.physical.spice')
def read(path):
 out={}
 with (gzip.open(path,'rt',encoding='utf8') if path.suffix=='.gz' else path.open(encoding='utf8')) as h: data=h.read()
 for line in re.sub(r'\r?\n\s*\+\s*',' ',data).splitlines():
  p=line.strip().split()
  if not p or p[0].startswith('*'):continue
  if p[0].lower()=='.subckt':
   name=p[1]
   assert name not in out
   out[name]=(p[2:],[])
  elif p[0].lower()=='.ends':name=None
  elif p[0][0] in 'Xx':
   end=next((i for i,z in enumerate(p) if '=' in z),len(p))
   par=dict(z.lower().split('=',1) for z in p[end:] if '=' in z)
   out[name][1].append((p[0],p[1:end-1],p[end-1],par))
  elif not line.startswith('.'):raise ValueError(line[:120])
 return out
def expand(sub,root):
 same=Counter();by_net=Counter();all_mos=Counter()
 def visit(typ,prefix,args):
  ports,base=sub[typ]
  assert len(ports)==len(args)
  mp=dict(zip(ports,args))
  for inst,pins,model,opts in base:
   ids=[mp.get(i,prefix+i) for i in pins]
   if model.startswith('sky130_fd_pr__'):
    assert len(ids)==4 and int(opts.get("nf","1"))==1 and int(opts.get("m","1"))==1
    key=model+' W'+str(Decimal(opts['w']).normalize())+' L'+str(Decimal(opts['l']).normalize())
    all_mos[key]+=1
    if ids[0]==ids[2]:
     same[key]+=1;by_net[ids[0]]+=1
   else:visit(model,prefix+inst+'/',ids)
 visit(root,'',sub[root][0])
 return all_mos,same,by_net
# Compare the SRAM master extracted from the full user wrapper.
def read_ext(stream):
    all_cells=Counter(); tied=Counter(); nodes=Counter()
    scale_ok=False
    for line in stream:
        if line.startswith("scale "):
            scale_ok=line.strip()=="scale 1000 1 500000"
        if not line.startswith("device "):continue
        fields=line.split()
        names=re.findall(r'"([^"]*)"',line)
        if fields[1]!='msubckt' or len(names)!=4 or not scale_ok:raise ValueError("Unexpected Magic record")
        dims=dict(a.split('=',1) for a in fields[7:9])
        w,l=[(Decimal(dims[x])*Decimal('.005')).normalize() for x in ('w','l')]
        name=fields[2]+' W'+str(w)+' L'+str(l)
        all_cells[name]+=1
        if names[2]==names[3]:
            tied[name]+=1
            nodes[names[2]]+=1
    return all_cells,tied,nodes

def verify():
    if not __debug__:raise SystemExit("Use Python without -O")
    a,b,_=expand(read(reference),TOP)
    c,d,layoutnodes=expand(read(V/'ram_dump.spice.gz'),'physical_macro_flat')
    with gzip.open(V/'extraction_feedback.txt.gz','rt',encoding='utf8') as fh:msg=fh.read()
    cnt=Counter(re.findall(r'connecting remainder to node ([^"]+)',msg))
    with gzip.open(P/'reports/precheck/sram-master.ext.gz','rt',encoding='utf8') as fh:
        e,f,topnodes=read_ext(fh)
    assert sum(cnt.values())==msg.count('feedback add')==22514
    assert len(cnt)==17448 and cnt==layoutnodes==topnodes
    assert a==c==e and b==d==f and sum(e.values())==99565
    h=hashlib.sha256()
    with gzip.open(V/'ram_dump.spice.gz','rb') as fh:
        for buf in iter(lambda:fh.read(1<<20),b''):h.update(buf)
    rec=json.loads((V/'terminal_audit.json').read_text(encoding='utf-8'))
    assert rec['extracted_sha256']==h.hexdigest()
    assert hashlib.sha256(reference.read_bytes()).hexdigest()==rec['sram_reference_sha256']
    assert dict(b)==rec['source_drain_tied_in_reference_and_layout_by_model_and_WL']
    print('OK  SRAM22 master: %d MOS, %d terminal warnings on %d nodes' % (sum(e.values()),sum(cnt.values()),len(cnt)))

if __name__=='__main__':verify()
