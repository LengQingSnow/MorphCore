"""Read reference SPICE and KLayout device tuples without any design modifications.
Coordinates and W,L are nm, junction area is nm^2, perimeter is nm.
"""
from collections import Counter,defaultdict
from pathlib import Path
from decimal import Decimal as D
import gzip, re, json
from well import check_projection,MASTERS
from gold import rows,check,sha,CORE,FRAME,DRIVER,RAM
HD='sky130_fd_sc_hd__'
RES='res_generic_po'
DIO='diode_pw2nd_05v5'
def source(p):
 records={}
 cell=None
 for line in re.sub(r'\r?\n\s*\+\s*',' ',p.read_text(encoding='utf8')).splitlines():
  fields=line.strip().split()
  if not fields or fields[0][0]=='*':continue
  token=fields[0].lower()
  if token=='.subckt':
   check(cell is None and fields[1] not in records,line[:88])
   cell=fields[1]
   records[cell]=(fields[2:],[])
  elif token=='.ends':
   check(cell and (len(fields)==1 or fields[1]==cell),line)
   cell=None
  elif token[0]=='x':
   check(cell,line)
   end=next((i for i,x in enumerate(fields) if '=' in x),len(fields))
   args=dict(z.lower().split('=',1) for z in fields[end:])
   check(len(args)==len(fields)-end,line[:80])
   records[cell][1].append((fields[0],fields[1:end-1],fields[end-1],args))
  else:check(token in ('.end','.global'),p.name,line[:80])
 check(cell is None,p)
 return records
def integer(v):
 w=int(v);check(w==v,v);return w
def dim(s):
 if s.lower().endswith('u'):return integer(D(s[:-1])/1000)
 return integer(D(s)*1000)
def expand(sub,root):
 ports=sub[root][0]
 check(len(set(ports))==len(ports),root)
 out=[]
 def visit(t,prefix,args,chain):
  check(t not in chain,t,chain)
  pins,body=sub[t]
  check(len(pins)==len(args),t)
  nets=dict(zip(pins,args))
  refs=set()
  for inst,terms,model,par in body:
   check(inst not in refs,t,inst)
   refs.add(inst)
   ids=tuple(nets.get(a,prefix+a) for a in terms)
   if model in sub:
    check(not par,inst)
    visit(model,prefix+inst+'/',ids,chain+(t,))
   else:
    check(model.startswith('sky130_fd_pr__'),t,model)
    family=model[len('sky130_fd_pr__'):]
    check(int(par.get('m','1'))==int(par.get('nf','1'))==1,model)
    if family==DIO:
     check(set(par)=={'perim','area'},model)
     a,b=integer(D(par['area'])/1000000),integer(D(par['perim'])/1000)
    else:
     check(set(par)<={'w','l','nf','m'},model,par)
     a,b=dim(par['w']),dim(par['l'])
    check(len(ids)==(2 if family in (RES,DIO) else 4),model,terms)
    out.append((family,a,b,*ids))
 visit(root,'@',ports,())
 return dict(zip(ports,ports)),out
def libraries(p,hd):
 d=source(hd)
 for name in (DRIVER+'.spice',RAM+'.physical.spice'):
  sub=source(p/'spi/lvs'/name)
  check(not set(d)&set(sub),'duplicated SPICE master')
  d.update(sub)
 return d
def readlayout(z,m):
 parts=defaultdict(list)
 ports=defaultdict(dict)
 for c,n,q in rows(z/'nodes.tsv.gz'):
  if c.startswith(HD) or c in (RAM,DRIVER):
   if not q or q.startswith('$'):continue
   check(q not in ports[c] and ',' not in q,c,q)
   ports[c][q]=n
 markers=json.loads((m/'geometry-summary.json').read_text())['body_projection']['markers']
 check(set(markers)==MASTERS,'missing body geometry')
 for name,entry in markers.items():
  node=check_projection(name,entry)
  check(name in ports,name,'missing standard cell')
  if 'VNB' not in ports[name]:ports[name]['VNB']=node
 for cell,typ,x,y,a,b,c,d,u,v in rows(m/'geometry-devices.tsv.gz'):
  ids=(a,b) if typ in (RES,DIO) else (a,b,c,d)
  check('0' not in ids and '' not in ids,cell,ids)
  parts[cell].append((typ,int(x),int(y),*ids))
 check(set(parts)<=set(ports),set(parts)-set(ports))
 return {n:(a,parts[n]) for n,a in ports.items()}
def summary(ports,records):
 nets=set(ports.values())
 counts=Counter()
 tied=0
 for row in records:
  counts['/'.join(map(str,row[:3]))]+=1
  nets.update(row[3:])
  if len(row)==7 and row[3]==row[5]:tied+=1
 return dict(signatures=dict(counts),devices=len(records),nets=len(nets),pins=len(ports),mos_tied=tied)
def pair(sub,phys,name):
 ref=expand(sub,name)
 x=phys[name]
 check(ref[0].keys()==x[0].keys() and len(set(x[0].values()))==len(x[0]),name,x[0],ref[0])
 a,b=summary(*ref),summary(*x)
 check(a==b,name,a,b)
 return ref,x,a
def details(p,hd,z,m):
 l=libraries(p,hd)
 q=readlayout(z,m)
 d={}
 for n in sorted(q):
  _,_,d[n]=pair(l,q,n)
 return d
if __name__=='__main__':
 import sys
 d=details(*map(Path,sys.argv[1:5]))
 print(len(d),sum(z['devices'] for z in d.values()),d[RAM]['mos_tied'])

