"""Device inventory from KLayout layer geometry, independent of the SPICE reference.
Coordinates in nm. No expected net names, dimensions or device count used to invent devices.
Run with klayout -b -r masks.py -rd result=derived.l2n.gz -rd gds=...
"""
import pya as k
from collections import Counter,defaultdict
import gzip,json,time,sys,itertools,re
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from well import read_marker,MASTERS,PORT
def ok(x,*msg):
 if not x:raise ValueError(msg)
def centerkey(box):return box.left+box.right,box.top+box.bottom
def center(pt):return round(pt.x*2000),round(pt.y*2000)
def wr(*z):
 dest.write('\t'.join(map(str,z))+'\n')
def polygons(r):
 return r.each_merged()
def polygon(reg,x,y):
 b=k.Box(int(x)-1,int(y)-1,int(x)+1,int(y)+1)
 return (reg&k.Region(b)).area()==4
def nm(v):
 value=round(v)
 ok(abs(value-v)<.0001,v)
 return value
ts=time.time()
db=k.LayoutToNetlist()
db.read_l2n(result)
nl=db.netlist()
g=k.Layout()
g.read(gds)
ok(g.dbu==db.internal_layout().dbu==.001)
def R(i,j=20):
 return k.Region(cell.shapes(g.layer(i,j))).merged()
def layer(name):
 return next(i for i in db.layer_indexes() if db.layer_name(i)==name)
def pointprobe(circuit,layername,x,y):
 pos=k.Point(x,y)
 n=db.probe_net(db.layer_by_name(layername),pos,None,circuit)
 if n is None:return 0
 ok(n.circuit().name==circuit.name,layername,pos,circuit.name,n.circuit().name)
 return n.cluster_id
print('KLayout GDS and extracted layout ready',round(time.time()-ts,3),flush=True)
RAM='sram22_256x32m4w8'
HD='sky130_fd_sc_hd__'
CST=HD+'conb_1'
DIO=HD+'diode_2'
# One index per graph layer. Querying a leaf here preserves local net identity.
class Grid:
 def __init__(self,c,name):
  self.parts=defaultdict(list)
  self.far=[]
  ix=layer(name)
  for n in c.each_net():
   r=db.polygons_of_net(n,ix,False)
   for p in r.each():
    b=p.bbox()
    item=(p,n.cluster_id)
    if b.width()*b.height()>5*10**8:
     self.far.append(item)
     continue
    for a in range(b.left//1000,b.right//1000+1):
     for v in range(b.bottom//1000,b.top//1000+1):self.parts[a,v].append(item)
 def __call__(self,x,y):
  pt=k.Point(x,y)
  hits=set(n for poly,n in itertools.chain(self.parts.get((x//1000,y//1000),()),self.far) if poly.inside(pt))
  ok(len(hits)<=1,x,y,hits)
  return next(iter(hits),0)
def side_terms(diff,b):
 x,y=b.center().x,b.center().y
 a=[diff(x,b.bottom-2),diff(x,b.top+2)]
 d=[diff(b.left-2,y),diff(b.right+2,y)]
 ok(bool(any(a))!=bool(any(d)),str(b),a,d)
 if any(a):w,l=b.width(),b.height()
 else:a=d;w,l=b.height(),b.width()
 count=sum(n>0 for n in a)
 return w,l,a[0] or a[1],a[1] or a[0],count
def warnboxes():
 issues=set()
 with gzip.open(result,'rt') as f:
  for line in f:
   if not line.startswith('H('):
    if line.startswith(('K(','B(','I(','Y(')):break
    continue
   ok('Expected two polygons on diff interacting with one gate shape (found 1) - gate shape ignored' in line and 'C('+RAM+')' in line,line[:360])
   pts=line.split("Q('(")[1].split(")'")[0].split(';')
   xy=[tuple(nm(float(v)*1e3) for v in z.split(',')) for z in pts]
   x,y=zip(*xy)
   k0=min(x)+max(x),min(y)+max(y)
   ok(k0 not in issues,line)
   issues.add(k0)
 return issues
def raw(c):
 for d in c.each_device():
  q=[d.net_for_terminal(i).cluster_id for i in 'DGSB']
  ok(all(q),c.name,q)
  yield center(d.trans.disp),[d.device_class().name,nm(d.parameter('W')*.001),nm(d.parameter('L')*.001),*q]
def gate_match(v1,v2):
 return v1[:3]==v2[:3] and v1[4]==v2[4] and v1[6]==v2[6] and sorted((v1[3],v1[5]))==sorted((v2[3],v2[5]))
def memory(c):
 warnings=warnboxes()
 print('Examine',len(warnings),'one-sided device messages',flush=True)
 nf=R(65)&(R(93,44)-R(64))
 pf=R(65)&R(64)&R(94)
 gate_n=(nf&R(66)).merged()
 gate_p=(pf&R(66)).merged()
 cid=R(81,2)
 n=gate_n&cid
 p=gate_p&cid
 special_p=p&R(78,44)&R(92,44)
 ok((p^special_p).is_empty(),'Unexpected special P implant')
 pd=(n.sized(-70).sized(70))|(n&R(65,44).sized(100))
 npd={centerkey(v.bbox()) for v in pd.each_merged()}
 mos={}
 for pt,v in raw(c):
  ok(pt not in mos,pt)
  mos[pt]=v
 original_count=len(mos)
 ctr=Counter()
 print('Indexing poly gate and adjacent diffusion shapes',flush=True)
 poly=Grid(c,'l4')
 for pg,r,dl,wl in [(True,p,'l2','l3'),(False,n,'l8','l9')]:
  diff=Grid(c,dl)
  well=Grid(c,wl)
  for v in polygons(r):
   b=v.bbox()
   ok(v.area()==b.area(),str(v))
   pt=centerkey(b);x,y=pt[0]//2,pt[1]//2
   w,l,sd,ds,count=side_terms(diff,b)
   gnet=poly(x,y)
   bulk=well(x,y)
   ok(gnet and bulk,dl,wl,pt,gnet,bulk)
   model='special_pfet_latch' if pg else ('special_nfet_latch' if pt in npd else 'special_nfet_pass')
   v2=[model,w,l,sd,gnet,ds,bulk]
   if pt in mos:
    v1=mos[pt]
    ok(not pg and count==2 and v1[0]=='nfet_01v8' and gate_match([model]+v1[1:],v2),'raw geometry conflict',pt,v1,v2)
    ctr['reclassified native']+=1
   else:
    if pg:
     ctr['COREID NCM region re-extracted']+=1
    else:
     ok(count==1 and pt in warnings,'unexpected missing',pt,v2)
     warnings.remove(pt);ctr['one-sided N warning matched']+=1
   if count==1:ctr['single diffusion edge']+=1
   mos[pt]=v2
  del diff,well
  print('Geometry pass',dl,dict(ctr),round(time.time()-ts,2),flush=True)
 ok(not warnings,len(warnings))
 allg=[centerkey(t.bbox()) for q in (gate_n,gate_p) for t in polygons(q)]
 ok(len(mos)==len(allg) and set(mos)==set(allg),'physical gate coverage',len(mos),len(allg),list(set(mos)-set(allg))[:3],list(set(allg)-set(mos))[:3])
 for pt,row in sorted(mos.items()):wr(c.name,*row,*pt)
 return dict(native=original_count,coverage=len(allg),details=ctr)
def stdcells(c):
 narrow=0
 count=0
 mos=[]
 for pt,row in raw(c):
  count+=1
  if row[0]=='nfet_01v8' and row[1]<420:
   ok(polygon(R(81,4),pt[0]//2,pt[1]//2),'special NFET not in STDCELL',c.name,pt)
   row[0]='special_nfet_01v8'
   narrow+=1
  wr(c.name,*row,*pt)
  mos.append(pt)
 r=R(65)&R(66)
 gates=list(polygons(r))
 ok(len(gates)==count,'missing standard cell gates',c.name,len(gates),count)
 if c.name==CST:
  cuts=R(66)&R(66,15)
  ok(cuts.size()==2)
  for v in polygons(cuts):
   b=v.bbox()
   ok(b.area()==v.area())
   x,y=b.center().x,b.center().y
   a=pointprobe(c,'l4',x,b.top+2);h=pointprobe(c,'l4',x,b.bottom-2)
   ok(a and h and h!=a and not pointprobe(c,'l4',x,y),c.name,a,h)
   wr(c.name,'res_generic_po',b.width(),b.height(),a,h,0,0,*centerkey(b))
 elif c.name==DIO:
  cath=(R(65)-R(66)-R(64))&R(93,44)&R(81,23)
  ok(cath.size()==1)
  v=next(polygons(cath)); b=v.bbox()
  a=pointprobe(c,'l9',b.center().x,b.center().y)
  if not a:
   # No local l9 cluster when KLayout has promoted the shared substrate.
   # Require a 64/59 VNB label and a physical 122/16 connection to the
   # *entire* N+ region. The parent test checks every projected occurrence.
   details=projected[c.name]
   ok(details['diffusion']==[b.left,b.bottom,b.right,b.top],c.name)
   a=details['local_port']
  h=pointprobe(c,'l8',b.center().x,b.center().y)
  ok(a and h and a!=h,c.name,a,h)
  wr(c.name,'diode_pw2nd_05v5',v.area(),v.perimeter(),a,h,0,0,*centerkey(b))
 return count,narrow
projected={}
r={'body_projection':{'markers':projected},'dbu_nm':1,'standard_fets':0,'narrow':0,'leaf_fets':0,'inventory':{}}
with gzip.open('geometry-devices.tsv.gz','wt',encoding='utf8',compresslevel=4,newline='\n') as dest:
 for cell in g.each_cell():
  name=cell.name
  c=nl.circuit_by_name(name)
  ok(c is not None,name)
  if name in MASTERS:projected[name]=read_marker(k,g,cell)
  if name!=CST:ok(R(66,15).is_empty(),name,'unexpected low-resistance marker')
  if name!=DIO:ok(R(81,23).is_empty(),name,'unexpected diode marker')
  if name==RAM:
   r['SRAM22']=memory(c)
  elif name.startswith(HD) or name=='morph_leaf_x32':
   count,narrow=stdcells(c)
   r['inventory'][name]=count
   r['leaf_fets' if name=='morph_leaf_x32' else 'standard_fets']+=count
   r['narrow']+=narrow
  else:
   ok(not any(c.each_device()) and R(65).is_empty() and R(66).is_empty(),name,'unexpected device geometry')
ok(set(projected)==MASTERS,'well pin inventory')
with open('geometry-summary.json','w') as f:json.dump(r,f,indent=2,sort_keys=True)
print('MASKS',r['standard_fets'],r['leaf_fets'],r['SRAM22'],'elapsed',round(time.time()-ts,3),flush=True)
