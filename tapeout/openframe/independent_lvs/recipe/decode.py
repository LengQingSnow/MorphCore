"""Dump physical connectivity exclusively from a KLayout layout-to-netlist database.
Invoke with klayout -b -r decode.py -rd result=derived.l2n.gz
All lengths and coordinates below are integer nanometres. Cluster IDs are local to the circuit.
"""
import gzip, json, re, time, collections, hashlib
import pya as k
def must(cond,*items):
 if not cond: raise RuntimeError(str(items))
def nm(x):
 y=round(x)
 must(abs(x-y)<0.0005, x)
 return y
def cid(n):return n.cluster_id if n is not None else 0
def mk(*xs):
 line='\t'.join(map(str,xs))
 must('\n' not in line and len(xs)==line.count('\t')+1,line)
 return line+'\n'
def build():
 t0=time.monotonic()
 db=k.LayoutToNetlist()
 db.read_l2n(result)
 nl=db.netlist()
 must(db.internal_layout().dbu==.001)
 roots=[z.name for z in nl.top_circuits()]
 print("Netlist roots",len(roots),roots[:5],flush=True)
 ttop=nl.circuit_by_name('openframe_project_wrapper') or nl.circuit_by_name('trial_library') or nl.top_circuit()
 print('Loaded',ttop.name,'elapsed',round(time.monotonic()-t0,2),flush=True)
 inventory={}
 cites=set()
 seen={}
 via_counts=collections.Counter()
 shapes=collections.Counter()
 with gzip.open('nodes.tsv.gz','wt',encoding='utf8',compresslevel=4,newline='\n') as nodes,gzip.open('cells.tsv.gz','wt',encoding='utf8',compresslevel=4,newline='\n') as out,gzip.open('mos.tsv.gz','wt',encoding='utf8',compresslevel=4,newline='\n') as devs:
  for c in nl.each_circuit():
   name=c.name
   must(name not in inventory,name)
   rec=inventory[name]=dict(pins={},devices={},nets=0,cells=0,vias=0)
   for n in c.each_net():
    nodes.write(mk(name,n.cluster_id,n.name))
    rec['nets']+=1
   for pin in c.each_pin():
    rec['pins'][str(pin.id())]=[pin.name(),cid(c.net_for_pin(pin.id()))]
   for d in c.each_device():
    model=d.device_class().name
    rec['devices'][model]=rec['devices'].get(model,0)+1
    q=[cid(d.net_for_terminal(i)) for i in 'DGSB']
    must(all(q),name,model,q)
    # The raw deck sets device_scaling=1e6. The stored lengths are um times 1e6.
    devs.write(mk(name,model,nm(d.parameter('W')*.001),nm(d.parameter('L')*.001),*q,round(d.trans.disp.x*1e3,4),round(d.trans.disp.y*1e3,4)))
   for i in c.each_subcircuit():
    child=i.circuit_ref()
    typ=child.name
    if typ.startswith('VIA_'):
     via_counts[name+' '+typ]+=1
     rec['vias']+=1
     continue
    loc=i.trans
    must(abs(loc.mag-1)<1e-10,name,typ,str(loc))
    o=str(loc).split()[0]
    if typ not in seen:
     seen[typ]=[p.id() for p in child.each_pin()]
    pins=seen[typ]
    wires=','.join(str(cid(i.net_for_pin(p))) for p in pins)
    out.write(mk(name,typ,o,nm(loc.disp.x*1000),nm(loc.disp.y*1000),wires))
    rec['cells']+=1
    if rec['cells']%50000==0:print(name,rec['cells'],flush=True)
   if rec['cells'] or rec['nets']>100:print(name,rec['cells'],rec['nets'],rec['devices'],flush=True)
 for name,order in seen.items():
  must(set(map(str,order))==set(inventory[name]['pins']))
 with open('hierarchy.json','w') as fp:
  json.dump(dict(top=ttop.name,roots=roots,circuits=inventory,cell_pin_order=seen,via_occurrences=via_counts,dbu_um=0.001),fp,sort_keys=True,indent=1)
 print('Decoded',len(inventory),'circuits',sum(via_counts.values()),'physical via instances',round(time.monotonic()-t0,3),'seconds',flush=True)
build()
