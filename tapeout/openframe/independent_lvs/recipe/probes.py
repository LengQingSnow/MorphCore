"""Physical landing checks on an already extracted, hierarchical KLayout database.
The probe schedule supplies coordinates, never connectivity. The clusters come from
the given database. Use the unmodified 1 nm OpenFrame GDS for the 122/16 markers.
"""
import pya as k
import csv,json,time,hashlib,sys
from pathlib import Path
from collections import defaultdict,Counter
sys.path.insert(0,str(Path(__file__).resolve().parent))
from well import MASTERS,read_marker,validate_parent,projected_pieces
from gold import CORE,FRAME,sha,check
p=Path(project)
gds=p/'gds'/(FRAME+'.gds')
schedule=p/'reports/integration/physical_probes.csv'
started=time.time()
db=k.LayoutToNetlist()
db.read_l2n(result)
nl=db.netlist()
top=nl.circuit_by_name(FRAME)
core=nl.circuit_by_name(CORE)
mock='control' in globals()
check(top and (core or mock) and db.internal_layout().dbu==.001)
check(not mock or not core)
if mock:gds=Path('/job/wrapper/jumper/shell_only.gds')
print('Topology reloaded',round(time.time()-started,1),flush=True)
def probe(c,layer,x,y):
    n=db.probe_net(db.layer_by_name(layer),k.Point(x,y),None,c)
    if not n:return None
    return [n.circuit().name,n.cluster_id,n.name]
names={64:['l3'],65:['l13','l14'],67:['l16'],68:['l18'],69:['l20'],70:['l22'],71:['l24'],72:['l26'],122:['l9']}
landings=[]
misses=[]
with schedule.open(encoding='utf8',newline='') as f:
    for r in csv.DictReader(f):
        net,pin,lev,x,y=r['net'],r['terminal'],int(r['gds_layer']),int(r['x_nm']),int(r['y_nm'])
        hits=[s for tag in names[lev] if (s:=probe(top,tag,x,y))]
        hits=[list(q) for q in sorted({tuple(v) for v in hits})]
        if len(hits)!=1:
            misses.append([pin,x,y,hits])
            continue
        landings.append([pin,lev,x,y,*hits[0]])
        if len(landings)%300==0:print('Landings',len(landings),round(time.time()-started,1),flush=True)
Path('landings.json').write_text(json.dumps(dict(gds=sha(gds),schedule=sha(schedule),rows=landings,misses=misses),indent=1)+'\n')
print('Landing scope',dict(Counter(u[4] for u in landings)),'unresolved',len(misses),misses[:3],flush=True)
check(len(landings)==1236 and not misses)
# Verify each location against actual polygons, even where two derived
# layer queries return the same electrical node at a tap.
index_by_layer={db.layer_name(j):j for j in db.layer_indexes()}
def verify_landings(items,scope):
    grouped=defaultdict(list)
    n=0
    for pin,lev,x,y,s,i,txt in items:
        if s!=scope.name:
            check(pin=='inverter_interstage' and s=='sky130_fd_sc_hd__buf_16',pin,s)
            continue
        grouped[i,lev].append([x,y,pin])
    net_idx={q.cluster_id:q for q in scope.each_net()}
    for (i,lev),probes in grouped.items():
        shapes=k.Region()
        for tag in names[lev]:
            shapes+=db.polygons_of_net(net_idx[i],index_by_layer[tag],True)
        # Grouped tests keep large power shapes out of per-probe calls.
        boxes=k.Region()
        for x,y,pin in probes:boxes.insert(k.Box(x-1,y-1,x+1,y+1))
        gaps=boxes-shapes
        check(gaps.is_empty(),scope.name,lev,i,str(gaps.bbox()),len(probes),probes[:1])
        n+=len(probes)
    print('Exact metal membership',scope.name,n,flush=True)
    return n
check(verify_landings(landings,top)==1235)
# An individual bridge contains two same-rail bands and one opposite-rail
# band. Derive identities by hitting the golden port center on each band.
bridge_map={}
for sc in top.each_subcircuit():
    cell=sc.circuit_ref()
    if cell.name not in ('vccd1_connection','vssd1_connection'):continue
    portal={}
    for n in cell.each_net():
        wire=db.polygons_of_net(n,index_by_layer['l22'],False)
        hits=[]
        for pin,lev,x,y,scope,phy,label in landings:
            if pin not in ('vccd1','vssd1') or lev!=70:continue
            pt=(sc.trans.inverted()*k.DPoint(x*.001,y*.001)).to_itype(.001)
            if any(a.inside(pt) for a in wire.each()):hits.append([pin,phy,x,y])
        check(len(hits)==1,cell.name,n.cluster_id,str(wire.bbox()),hits)
        portal['bridge-'+str(n.cluster_id)]=hits[0]
    check(len(portal)==3,portal)
    bridge_map[cell.name]=portal
check(len(bridge_map)==2 and len({(i[2],i[3]) for b in bridge_map.values() for i in b.values()})==6,bridge_map)
Path('bridges.json').write_text(json.dumps(bridge_map,sort_keys=True,indent=1)+'\n')
print('Six physical met3 bands',bridge_map,flush=True)
if mock:
    print('Shell-only test',len({(r[4],r[5]) for r in landings}),'clusters. No core present and no LVS verdict.',flush=True)
    sys.exit(0)
# Validate externally accessible core nets from probes in core-local coordinates.
place=[s.trans for s in top.each_subcircuit() if s.circuit_ref().name==CORE]
check(len(place)==1)
inverse=place[0].inverted()
contacts=[]
for pin,lev,x,y,*a in landings:
    if not pin.startswith('mprj/'):continue
    pt=(inverse*k.DPoint(.001*x,.001*y)).to_itype(.001)
    hit=probe(core,names[lev][0],pt.x,pt.y)
    check(hit and hit[0]==CORE,pin,pt,hit)
    contacts.append([pin,lev,pt.x,pt.y,*hit])
check(len(contacts)==298 and verify_landings(contacts,core)==298)
Path('core-contacts.json').write_text(json.dumps(contacts,indent=1)+'\n')
print('Core-side contacts',len(contacts),'unique',len(set(a[5] for a in contacts)),flush=True)
# Some filler, diode or constant subcircuit ports may have no propagated VNB
# pin on a particular instance. Check ALL of their transformed p-well markers.
# Net identity is queried at a routed VSS metal contact, not inferred by name.
layout=k.Layout()
layout.read(str(gds))
check(layout.dbu==.001)
marks={}
for t in layout.each_cell():
    if not t.name.startswith(('sky130_fd_sc_hd__fill_','sky130_fd_sc_hd__diode_','sky130_fd_sc_hd__conb_')):continue
    marks[t.name]=read_marker(k,layout,t)
check(set(marks)==MASTERS,'marker population',list(marks))
print('Local VNB label geometry',marks,flush=True)
del layout
index=next(i for i in db.layer_indexes() if db.layer_name(i)=='l9')
out={}
for scope,rows,prefix in [(core,contacts,'mprj/VSS/'),(top,landings,'u_resetbuf/VGND')]:
    ids={r[5] for r in rows if r[0].startswith(prefix)}
    check(len(ids)==1,scope.name,ids)
    gnd=next(n for n in scope.each_net() if n.cluster_id in ids)
    pts=k.Region()
    count=Counter()
    for s in scope.each_subcircuit():
        name=s.circuit_ref().name
        if name not in marks:continue
        for x,y,bx,by in projected_pieces(marks[name]):
            low=(s.trans*k.Point(x,y).to_dtype(.001)).to_itype(.001)
            high=(s.trans*k.Point(bx,by).to_dtype(.001)).to_itype(.001)
            box=k.Box(low,high)
            check(box.area()==(bx-x)*(by-y),name,'projection error')
            pts.insert(box)
        count[name]+=1
    print('Checking p-well probes',scope.name,sum(count.values()),'against',gnd.cluster_id,flush=True)
    cover=db.polygons_of_net(gnd,index,True)
    # Limit clipping at the top to the reset row.
    if scope==top:
        limits=pts.bbox().enlarged(1000)
        cover=cover & k.Region(limits)
    outside=pts-cover
    out[scope.name]=dict(markers=dict(count),total=sum(count.values()),cluster=gnd.cluster_id,
                         outside_area_nm2=outside.area(),example=str(outside.bbox()),layer='l9',marker='122/16',
                         projected={n:marks[n] for n in count},covered_area_nm2=pts.area())
    print(scope.name,'outside',outside.area(),str(outside.bbox()),flush=True)
    validate_parent(out[scope.name],gnd.cluster_id)
    del cover,pts,outside
Path('bulk.json').write_text(json.dumps(out,indent=2,sort_keys=True)+'\n')
check(all(q['outside_area_nm2']==0 and q['total']>0 for q in out.values()),'unconnected marker',out)
print('PASS physical probes',round(time.time()-started,2),flush=True)
