"""Second LVS pass: compare the complete connected hierarchy in KLayout.
Retain all powered standard cell and SRAM ports, including unconnected terminals.
Only the two passive OpenFrame bridge masters have no logical subcircuits. Their
conductive shapes are already present in the top-level metal extraction.
"""
import pya as k
import json,gzip,time,sys,gc
from collections import Counter
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from boundaries import *
from native import make
from graphs import libraries,readlayout,pair
from witness import exact,refine
from spice_view import cvc_ports
class Side:
    def __init__(self):
        self.nl=k.Netlist();self.classes={}
        self.refs={};self.pin_order={}
    def leaf(self,name,ports,records):
        _,nodes=make(name,ports,records,self.nl,self.classes)
        self.refs[name]=self.nl.circuit_by_name(name)
        self.pin_order[name]=sorted(ports)
        return nodes
    def begin(self,name,ports):
        self.cell=k.Circuit()
        self.cell.name=name;self.nl.add(self.cell)
        self.refs[name]=self.cell
        self.nodes={};self.pin_order[name]=sorted(ports)
        for label,key in sorted(ports.items()):
            p=self.cell.create_pin(label)
            self.cell.connect_pin(p.id(),self.node(key))
    def node(self,key):
        if key not in self.nodes:
            self.nodes[key]=self.cell.create_net('N'+str(len(self.nodes)))
        return self.nodes[key]
    def child(self,name,master,connections):
        sub=self.cell.create_subcircuit(self.refs[master],name)
        check(len(connections)==len(self.pin_order[master]),master,connections)
        for i,pin in enumerate(self.pin_order[master]):
            sub.connect_pin(i,self.node(connections[pin]))
def fixture():
    def run(fault):
        m=HD+'inv_1'
        ah={'A':'A','Y':'Y','G':'G','P':'P'}
        arms=[]
        cmp=k.NetlistComparer();cmp.dont_consider_net_names=True
        for flip in (False,fault):
            s=Side()
            leaf=s.leaf(m,{n:n for n in ['A','Y','S','V']},[('nfet_01v8',500,150,'Y','A','S','S'),('pfet_01v8',600,150,'Y','A','V','V')])
            s.begin('probe_top',ah)
            s.child('A1',m,dict(A='A',Y='mid',S='G',V='P'))
            s.child('A2',m,dict(A='P' if flip else 'mid',Y='Y',S='G',V='P'))
            arms.append((s,leaf))
        (a,leaf_a),(b,leaf_b)=arms
        for ns1,ns2 in [(leaf_a,leaf_b),(a.nodes,b.nodes)]:
            for loc in ns1:cmp.same_nets(ns1[loc],ns2[loc],True)
        return cmp.compare(a.nl,b.nl)
    check(run(False) and not run(True),'wiring fault self-test')
    print('Hierarchical control: two inverters pass. Shorting stage 2 input to VPWR fails as expected.',flush=True)
def full(p,intent,z,m,pr):
    start=time.time()
    def report(*s):print('elapsed',round(time.time()-start,1),*s,flush=True)
    # Compare power-inclusive logic with the independent ODB export first.
    for cell in (FRAME,CORE):audit(p,intent,cell)
    h,frame,core,bodies,external,nodes,labels,local,cells=linkage(z,pr,p,intent)
    indexed=placement(z)
    left=Side();right=Side();cmp=k.NetlistComparer()
    cmp.dont_consider_net_names=True
    lib=libraries(p,p/'independent_lvs/reference/sky130_fd_sc_hd.spice')
    graph=readlayout(z,m)
    check(len(graph)==246 and set(graph)==set(local))
    leaf_devices={}
    for name in sorted(graph):
        g,l,detail=pair(lib,graph,name)
        witness,unique=refine(g,l,lambda *v:None)
        check(unique and exact(g,l,witness),'device fault',name)
        a=left.leaf(name,*g);b=right.leaf(name,*l)
        for u,v in witness.items():cmp.same_nets(a[u],b[v],True)
        leaf_devices[name]=len(g[1])
    report('Leaf circuits loaded',len(graph),'devices per master set',sum(leaf_devices.values()))
    del lib,graph;gc.collect()
    stats={}
    pins,physical,aliases,unused=cvc_ports(external)
    floating={i for _,i in unused}
    label_to_id={wire:ident for ident,wire in physical.items()}
    for a,b in aliases:label_to_id[b]=label_to_id[a]
    for parent,t in [(CORE,core),(FRAME,frame)]:
        exported={ident(q[1]):ident(q[2]) for q,v in group(intent/(parent+'.expected.gz')) if q[0]=='PORT'}
        if parent==CORE:observed={name:cid for name,cid in core.forward.items()}
        else:observed=label_to_id
        check(set(exported)==set(observed),parent,'external pin set mismatch')
        for n,w in exported.items():
            if parent==FRAME and n in EDGES:
                check(t.reverse[observed[n]].startswith(n+'@'),n)
            else:check(t.forward[w]==observed[n],n,w,observed[n])
        left.begin(parent,exported);right.begin(parent,observed)
        for w in set(exported.values()):cmp.same_nets(left.nodes[w],right.nodes[observed[w]],True)
        mapped=set(exported.values())
        mapped_phys=set(observed.values())
        count=terms=nc=bridges=expanded=0
        for row,wants in group(intent/(parent+'.expected.gz')):
            if wants is None:continue
            inst,master,o,x,y=row
            key=(master,o,int(x),int(y))
            actual=instance_links(key,indexed[parent].pop(key),labels,local,bodies[parent])
            if master in SUPPLY_TERMINALS:
                check(not wants,master)
                validate_bridge(master,actual,pr,t)
                bridges+=1;continue
            check(set(wants)==set(actual),key)
            ai={};bi={}
            for pin,net in wants.items():
                value=actual[pin]
                if not net:
                    net='~'+inst+'/'+pin
                    if not value:value=net
                    nc+=1
                else:check(value,'physical open',key,pin)
                if parent==FRAME:check(value not in floating,'inactive carrier landing used')
                ai[pin]=net;bi[pin]=value
            count+=1
            left.child('S'+str(count),master,ai)
            right.child('X'+str(count),master,bi)
            expanded+=leaf_devices.get(master,0)
            for pin,u in ai.items():
                v=bi[pin]
                if u not in mapped:
                    check(v not in mapped_phys,'short',pin,inst)
                    cmp.same_nets(left.nodes[u],right.nodes[v],True)
                    mapped.add(u);mapped_phys.add(v)
            if count%50000==0:report(parent,'paired instances',count)
            terms+=len(wants)
        check(not indexed[parent] and len(left.nodes)==len(right.nodes)==len(mapped),parent,'node count')
        stats[parent]=dict(instances=count,terminals=terms,nets_including_nc=len(mapped),opens_in_both=nc,
                           cell_devices=expanded,external=len(exported),passive_power_bridges=bridges)
        report(parent,stats[parent])
    check(left.nl.top_circuit().name==right.nl.top_circuit().name==FRAME)
    report('Starting KLayout NetlistComparer with all device classes and terminal anchors.')
    ok=cmp.compare(left.nl,right.nl)
    rec=dict(matched=ok,cell_types=len(leaf_devices),cell_devices=sum(leaf_devices.values()),
             parent_stats=stats,top=FRAME,negative_control_rejected=True,gds_sha256=sha(p/'gds'/(FRAME+'.gds')),
             total_expanded_devices=sum(x['cell_devices'] for x in stats.values()))
    Path('hierarchical-match.json').write_text(json.dumps(rec,indent=2,sort_keys=True)+'\n')
    check(ok,'KLayout hierarchical comparator detected a difference')
    report('PASS KLayout complete hierarchy',rec['total_expanded_devices'],'expanded devices')
fixture()
if 'project' in globals():full(*map(Path,[project,intent,decoded,masks,probe_dir]))
