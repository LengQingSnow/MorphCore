"""Independent extraction from the merged GDS. Check all shell BTerms and contact to real core metal."""
from pathlib import Path
import pya as k, csv, json, sys, os, hashlib
from collections import defaultdict, Counter
sys.stdout.reconfigure(line_buffering=True)
meta=json.loads(Path('routing.json').read_text())
stream=json.loads(Path('stream.json').read_text())
name='openframe_project_wrapper'
file=Path(name+'.gds')
assert hashlib.sha256(file.read_bytes()).hexdigest()==stream['wrapper_gds_sha256']
l=k.Layout()
l.read(str(file))
t=l.top_cell()
assert t.name==name and l.dbu==.001 and l.cells()==stream['cell_count']
insts={}
for i in t.each_inst():
    key=next(n for n,(master,x,y) in meta['components'].items() if master==i.cell.name and i.trans==k.Trans(x,y))
    assert key not in insts
    insts[key]=i
assert len(insts)==8 and set(insts)==set(meta['components'])
core=insts['mprj']
offset=core.trans
summary={'gds_sha256':stream['wrapper_gds_sha256'],'cells':l.cells(),'core_contacts':{},'checks':{}}
def clean(r):
    r.remove_properties()
    return r.merged()
def shell(layer,dt=20):
    idx=l.layer(layer,dt)
    r=k.Region(t.shapes(idx))
    for n,i in insts.items():
        if n!='mprj':
            r+=k.Region(i.cell.begin_shapes_rec(idx)).transformed(i.trans)
    return clean(r)
def core_metal(layer):
    idx=l.layer(layer,20)
    # Only core shapes reaching the boundary can interact with the shell.
    # Include recursive metal and pin-layer drawings (not text). Verify overlap
    # specifically on 20, not solely on a label or pin-purpose rectangle.
    if layer==72:
        r=k.Region(core.cell.begin_shapes_rec(idx))
    else:
        r=k.Region()
        for b in [k.Box(-1000,-1000,2500,1921000),k.Box(1717500,-1000,1721000,1921000),
                  k.Box(-1000,-1000,1721000,2500),k.Box(-1000,1917500,1721000,1921000)]:
            r+=k.Region(core.cell.begin_shapes_rec_overlapping(idx,b))
    return clean(r).transformed(offset)

labels={}
for layer in [69,70]:
    for sh in t.shapes(l.layer(layer,5)).each():
        a=sh.text
        labels[(layer,a.string,a.x,a.y)]=a
expected={(int(m[-1])+67,n,(x+u)//2,(y+v)//2) for n,boxes in meta['pins'].items() for m,x,y,u,v in boxes}
assert set(labels)==expected
summary['boundary_labels']=len(labels)
gold=k.Layout()
gold.read('/t/handoff_20261215/verification/golden/gds/openframe_project_wrapper_empty.gds')
inside=k.Region(k.Box(0,0,3166630,4766630))
for layer in [69,70,71,72]:
    for dt in [16,20,44]:
        r=shell(layer,dt)
        ref=clean(k.Region(gold.top_cell().begin_shapes_rec(gold.layer(layer,dt))))
        diff=(r^ref) if dt==16 else ((r^ref)-inside)
        assert diff.is_empty(), ('perimeter mismatch',layer,dt,diff.bbox(),diff.size())
summary['checks']['golden_pin_xor_and_outside_die_xor']='pass'
print('OpenFrame exterior and labels verified')

points=[]
for layer,n,x,y in expected:
    # Unused supply domains are separate pass-through terminals on the frame.
    # They have no corresponding wrapper mesh. Keep them electrically distinct here.
    net=meta['net_assignment'][n]
    if n.startswith('v') and n not in ('vccd1','vssd1'): net=f'{n}@{x},{y}'
    points.append((net,n,layer,x,y))
contacts=defaultdict(list)
src={r['wrapper_port']:r for r in csv.DictReader(Path('/t/integration/pin-map.csv').open())}
for net,port in meta['macro_ports'].items():
    if net.startswith('v'):continue
    rec=src['resetb_l' if net=='rst_buf_n' else net]
    assert rec['macro_port']==port
    layer=int(rec['layer'][-1])+67
    box=k.Box(*[int(round(float(rec[p])*1000)) for p in ('x_min_um','y_min_um','x_max_um','y_max_um')])
    local=k.Region(core.cell.shapes(l.layer(layer,16)))
    assert (k.Region(box)-local).is_empty(),(port,box)
    contacts[layer].append((net,port,box.transformed(offset)))
for row in csv.DictReader(Path('power_access.csv').open()):
    pg=row['macro_pin']
    net={'VDD':'vccd1','VSS':'vssd1'}[pg]
    box=k.Box(*[int(row[k]) for k in ('x0_nm','y0_nm','x1_nm','y1_nm')])
    contacts[72].append((net,pg+'/'+row['edge']+'/'+str(box.center().y),box.transformed(offset)))
conductors={z:shell(z) for z in (67,68,69,70,71,72)}
cuts={z:shell(z,44) for z in (67,68,69,70,71)}
assert [cuts[z].size() for z in (67,68,69,70,71)]==[58,10,sum(meta['signal_vias'].values())+8,17508+sum(meta['signal_via3'].values()),sum(meta['via4_counts'].values())]
for layer,space in [(69,140),(70,300),(71,400),(72,1600)]:
    metal=core_metal(layer)
    r=conductors[layer]
    common=metal&r
    allowed=k.Region()
    count=Counter()
    for net,port,box in contacts[layer]:
        contact=common&k.Region(box)
        assert not contact.is_empty() and contact.area()>0,('open',layer,port,str(box))
        if layer!=72:
            summary.setdefault('signal_contacts',{})[port]={'net':net, 'layer':layer, 'overlap_nm2':contact.area(), 'overlap_bbox_nm':str(contact.bbox())}
        if layer==72:
            assert contact.area()==box.area(),('partial supply overlap',port,contact,box)
        p=contact.bbox().center()
        points.append((net,'mprj/'+port,layer,p.x,p.y))
        allowed.insert(box)
        count[net]+=1
    bad=common-allowed
    assert bad.is_empty(),('unexpected metal overlap',layer,bad.size(),bad.bbox())
    assert common.size()==len(contacts[layer]),('contact count',layer,common.size(),len(contacts[layer]))
    # Each touching pair must satisfy min spacing to all other conductors.
    isolated=metal.not_interacting(r)
    viol=isolated.separation_check(r,space)
    assert viol.is_empty(),('core-shell spacing',layer,viol.size(),viol.bbox())
    summary['core_contacts'][f'met{layer-67}']={'count':common.size(),'nets':dict(count),'interface_area_nm2':common.area()}
    print(layer,'physical overlaps',common.size(),'contact area',common.area())
    del metal,isolated

# Connectivity from polygons, independent of labels. No implicit supply or
# name-based connection is made. Supply and ground must reach every point.
netlist=k.LayoutToNetlist(name,.001)
for z,r in conductors.items():
    netlist.register(r,f'met{z-67}')
    netlist.connect(r)
for z,r in cuts.items():
    netlist.register(r,f'via{z-67}')
    netlist.connect(conductors[z],r)
    netlist.connect(r,conductors[z+1])
# Include all LI and M1 from the five HD masters. Distinct, untied body pins
# are resolved using drawn NWELL plus a local substrate minus NWELL. Only drawn
# tap diffusion with real licon contacts can join either well to the LI network.
nwell=shell(64)
# Include the continuous substrate around both NWELL ends so that clipping
# this local model does not create an artificial island along the north edge.
row=k.Region(nwell.bbox().enlarged(2000))
pwell=row-nwell
assert pwell.size()==1
taps=shell(65,44)
tcuts=shell(66,44).interacting(taps)
assert taps.size()==4 and tcuts.size()==6
assert nwell.size()==1
assert (tcuts-conductors[67]).is_empty()
assert (tcuts-taps).is_empty()
for reg,tag in [(nwell,'nwell'),(pwell,'substrate'),(taps,'tap'),(tcuts,'licon_tap')]:
    netlist.register(reg,tag)
    netlist.connect(reg)
netlist.connect(taps,nwell)
netlist.connect(taps,pwell)
netlist.connect(taps,tcuts)
netlist.connect(tcuts,conductors[67])
conductors[64]=nwell
conductors[122]=pwell
conductors[65]=taps
count=Counter()
for key,i in insts.items():
    if not i.cell.name.startswith('sky130_fd_sc_hd__'):continue
    for gds_layer,dt,probe_layer in [(67,5,67),(68,5,68),(64,5,64),(64,59,122)]:
        for sh in i.cell.shapes(l.layer(gds_layer,dt)).each():
            if not sh.is_text():continue
            a=sh.text
            pin=a.string
            net={'A':'resetb_l','X':'rst_buf_n','VPWR':'vccd1','VPB':'vccd1','VGND':'vssd1','VNB':'vssd1'}[pin]
            pt=i.trans*k.Point(a.x,a.y)
            points.append((net,key+'/'+pin,probe_layer,pt.x,pt.y))
            count[pin]+=1
    if key.startswith('u_rsttap'):
        for n,d in [('vccd1',1730),('vssd1',640)]:
            q=i.trans*k.Point(230,d)
            points.append((n,key+'/tie',65,q.x,q.y))
# The non-inverting buffer contains a local interstage LI node. Probing it
# explicitly makes a bridge to A, X, the substrate or a supply fail the test.
q=insts['u_resetbuf'].trans*k.Point(2780,1175)
points.append(('u_resetbuf/internal','inverter_interstage',67,q.x,q.y))
assert count=={'A':2,'X':2,'VGND':5,'VPWR':5,'VPB':3,'VNB':3},count
summary['hd_pin_labels']=dict(count)
summary['body_taps']={'regions':taps.size(),'contacts':tcuts.size(),'nwell_regions':nwell.size()}
netlist.extract_netlist()
circ=netlist.netlist().top_circuit()
all_clusters={n.cluster_id for n in circ.each_net()}
print('Extracted physical clusters',len(all_clusters))
by_net=defaultdict(set)
by_id=defaultdict(set)
probes=[]
for n,p,layer,x,y in sorted(points):
    group=netlist.probe_net(conductors[layer],k.Point(x,y))
    assert group is not None,('unattached',n,p,layer,x,y)
    ident=group.cluster_id
    by_net[n].add(ident)
    by_id[ident].add(n)
    probes.append([n,p,layer,x,y,ident])
with Path('physical_probes.csv').open('w',newline='') as f:
    csv.writer(f).writerows([['net','terminal','gds_layer','x_nm','y_nm','cluster'],*probes])
opens={n:sorted(v) for n,v in by_net.items() if len(v)!=1}
shorts={str(c):sorted(v) for c,v in by_id.items() if len(v)!=1}
unprobed=all_clusters-set(by_id)
summary.update({'physical_probes':len(probes),'distinct_electrical_groups':len(by_net),'extracted_clusters':len(all_clusters),
 'opens':opens,'shorts':shorts,'unprobed_clusters':sorted(unprobed),'via_counts':{f'via{z-67}':r.size() for z,r in cuts.items()},
 'supply_probes':{n:sum(p[0]==n for p in probes) for n in ['vccd1','vssd1']}})
print('opens',opens,'shorts',shorts,'floating',len(unprobed),'power',summary['supply_probes'])
Path('connectivity.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
if unprobed:
    for node in circ.each_net():
        if node.cluster_id in unprobed:
            print('Investigating cluster',node.cluster_id)
            for zi,reg in {**conductors,**{1000+z:r for z,r in cuts.items()}}.items():
                sub=netlist.shapes_of_net(node,reg,True)
                if not sub.is_empty():print('floating metal',zi,sub.size(),sub.bbox())
assert not opens and not shorts and not unprobed
assert len(probes)==913+20+278+20+4+1
print('PASS: all distinct shell wires, cuts, terminals, and physical core contacts')
