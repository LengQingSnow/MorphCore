"""Strict KLayout NetlistComparer, one fully expanded cell at a time.
Compare GDS devices against source SPICE. Anchor every external pin by name.
Explicit model and geometry are part of device class identity.
"""
import pya as k
from pathlib import Path
import json,sys,time,gc
sys.path.insert(0,str(Path(__file__).resolve().parent))
from graphs import *
from witness import exact,refine
def make(name,pins,records,nl=None,classes=None):
 if nl is None:nl=k.Netlist()
 c=k.Circuit();c.name=name;nl.add(c)
 if classes is None:classes={}
 nets={}
 def node(label):
  if label not in nets:nets[label]=c.create_net('wire_'+str(len(nets)))
  return nets[label]
 for pin,term in sorted(pins.items()):
  p=c.create_pin(pin)
  c.connect_pin(p.id(),node(term))
 for i,row in enumerate(records):
  typ,x,y=row[:3]
  key=row[:3]
  if key not in classes:
   if typ==DIO:cls=k.DeviceClassDiode()
   elif typ==RES:cls=k.DeviceClassResistor()
   else:cls=k.DeviceClassMOS4Transistor()
   cls.name='{}_{}_{}'.format(typ,x,y)
   nl.add(cls)
   classes[key]=cls
  d=c.create_device(classes[key],'M'+str(i))
  # No device combination, tolerance, pin exchange or net purging.
  if typ==DIO:
   tags=[q.name for q in classes[key].terminal_definitions()]
   check(tags in (['A','C'],['A','K']),tags)
  elif typ==RES:
   tags='AB';d.set_parameter('R',1.0)
  else:
   tags='DGSB'
   d.set_parameter('W',x/1000.0)
   d.set_parameter('L',y/1000.0)
  for tag,terminal in zip(tags,row[3:]):
   d.connect_terminal(tag,node(terminal))
 return nl,nets
def compare(name,a,b,hints=None):
 left,ref=make(name,*a)
 right,lay=make(name,*b)
 cmp=k.NetlistComparer()
 cmp.dont_consider_net_names=True
 for label in a[0]:
  cmp.same_nets(ref[a[0][label]],lay[b[0][label]],True)
 if hints:
  for src,tgt in hints.items():
   if src not in a[0]:cmp.same_nets(ref[src],lay[tgt],True)
 return cmp.compare(left,right)
def main():
 started=time.time()
 print('Initializing KLayout strict graph comparison.',flush=True)
 lib=libraries(Path(project),Path(hdlib))
 q=readlayout(Path(decoded),Path(masks))
 d={};ctrl={}
 for name in sorted(q,key=lambda n:(n==RAM,n)):
  a,b,details=pair(lib,q,name)
  if name==RAM:print('Starting SRAM22,',len(d),'other cell graphs checked.',flush=True)
  mapping,complete=refine(a,b,print if name==RAM else lambda *v:None)
  check(complete and exact(a,b,mapping),'inexact connectivity',name)
  # The graph witness is checked both ways before we require the same net pairs
  # in NetlistComparer. Ports are always anchored by name, even for symmetric pins.
  match=compare(name,a,b,mapping if name==RAM else None)
  if name==RAM:
   with gzip.open("sram-witness.json.gz","wt",encoding="utf8") as fp:
    json.dump(mapping,fp,sort_keys=True)
   bad=dict(b[0])
   bad['din[0]'],bad['din[1]']=bad['din[1]'],bad['din[0]']
   try: exact(a,(bad,b[1]),mapping)
   except ValueError:ctrl['SRAM22 swapped din[0:1]']=True
   else:raise ValueError('SRAM22 pin swap missed')
  if not match:
   print('MISMATCH',name,flush=True)
  d[name]=dict(details,klayout_match=match,net_bijection=complete)
  if name in (HD+'inv_1',HD+'nand2_1',HD+'diode_2',DRIVER):
   m=dict(b[0]);p='DIODE' if name==HD+'diode_2' else 'A'
   alt='VNB' if name==HD+'diode_2' else 'VPWR'
   m[p],m[alt]=m[alt],m[p]
   ctrl[name]=not compare(name,a,(m,b[1]))
   print(name,'match',match,'reject swapped input and rail',ctrl[name],flush=True)
  if len(d)%50==0:print('Compared',len(d),flush=True);gc.collect()
 with open('leaf-compare.json','w') as fh:
  json.dump(dict(results=d,refused_faults=ctrl,input_spice_sha256=sha(hdlib)),fh,indent=2,sort_keys=True)
 check(len(d)==246 and all(x['klayout_match'] for x in d.values()) and len(ctrl)>=3 and all(ctrl.values()),'physical or control mismatch')
 print('PASS independent leaf device graph comparison',len(d),'cells.',round(time.time()-started,3),'s',flush=True)
if 'decoded' in globals():main()
