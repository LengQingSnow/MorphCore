"""Compare GDS and powered GL terminal partitions, independently of net numbering.
KLayout -> child terminal at the actual placement -> KLayout parent metal cluster.
ODB -> actual ODB terminal -> independently parsed and verified named GL connection.
Every powered terminal is included, even if its reference net is deliberately open.
"""
from collections import defaultdict,Counter
from pathlib import Path
import gzip,hashlib,csv,json,os,sys
from gold import *
from graphs import HD,DIO,RES
from well import validate_parent,check_projection
ORI={'r0':'R0','r90':'R90','r180':'R180','r270':'R270',
     'm0':'MX','m90':'MY','m45':'MXR90','m135':'MYR90'}
SUPPLY_TERMINALS={'vccd1_connection':'vccd1','vssd1_connection':'vssd1'}
EDGES={'vdda1','vdda2','vdda','vddio','vccd2','vccd','vssa1','vssa2','vssa','vssd2','vssd','vssio'}
MARKERS=(HD+'fill_',HD+'diode_',HD+'conb_')
def readjson(f):return json.loads(f.read_text(encoding='utf8'))
def slot(master,orient,x,y):
    return master,ORI[orient],int(x),int(y)
def join_pin_map(master,labels,values):
    check(len(labels)==len(values),master,len(labels),values)
    d={}
    for key,val in zip(labels,values):
        check(key and (key not in d or d[key]==val),'conflicting pins',master,key,values)
        d[key]=val
    return d
def combine_pins(key,expected,actual,ground):
    check(not actual.keys()-set(expected),'extra exposed pin',key,actual.keys()-set(expected))
    if key[0].startswith(MARKERS):
        check(ground and 'VNB' in expected,'missing substrate test',key)
        check(actual.get('VNB') in (None,0,ground),'contradictory VNB',key,actual,ground)
        actual['VNB']=ground
    check(set(expected)==set(actual),'missing cell pin',key,set(expected)-set(actual))
    return actual
def landing_variant(pin,alias,x,y):
    if pin in EDGES:
        check(alias==pin,alias,pin)
        return f'{pin}@{x},{y}'
    return alias

class Partition:
    def __init__(self,cell):
        self.name=cell
        self.forward={};self.reverse={}
        self.count=Counter();self.nc=0;self.connected=0
        self.digest=hashlib.sha256()
    def add(self,term,net,cid):
        is_open=not net
        if is_open:
            net='~NC/'+term
            if not cid:cid=net
        else:
            check(cid,'missing physical terminal',self.name,term,net)
        if net in self.forward and self.forward[net]!=cid:
            raise ValueError(('open',self.name,term,net,self.forward[net],cid,self.reverse.get(cid)))
        if cid in self.reverse and self.reverse[cid]!=net:
            raise ValueError(('short',self.name,term,net,self.reverse[cid],cid))
        if is_open:self.nc+=1
        else:self.connected+=1
        self.forward[net]=cid;self.reverse[cid]=net
        self.count[net]+=1
        self.digest.update(f'{term}\t{net}\t{cid}\n'.encode())
    def stats(self):
        check(len(self.forward)==len(self.reverse) and self.nc+self.connected==sum(self.count.values()),'terminal accounting')
        return dict(wired=self.connected,deliberately_open=self.nc,net_groups=len(self.forward)-self.nc,
                    singleton_groups=sum(1 for x in self.count.values() if x==1),
                    terminal_sha256=self.digest.hexdigest(),missing=0,shorts=0,opens=0)
    def reject(self,pin,net,id2):
        try:self.add(pin,net,id2)
        except ValueError as ex:return str(ex)
        raise ValueError('Fault was accepted',self.name,pin,net,id2)

def pin_schedule(p,pr,intent):
    # Rebuild named top-level equivalence classes from GL. The probe CSV is only
    # a physical coordinate schedule. Cross-check its port groups and its hashes.
    f=p/'reports/integration/physical_probes.csv'
    data=readjson(pr/'landings.json')
    check(data['gds']==sha(p/'gds'/(FRAME+'.gds')) and data['schedule']==sha(f),'probe inputs')
    check(not data['misses'],'unresolved landings')
    cells={};ports={};seen=set();names={}
    for row,pins in group(intent/(FRAME+'.expected.gz')):
        if row[0]=='PORT':ports[ident(row[1])]=ident(row[2])
        elif pins is not None:cells[row[0]]=pins
    top=Partition(FRAME)
    schedule=list(csv.DictReader(f.open(encoding='utf8',newline='')))
    check(len(schedule)==len(data['rows'])==1236 and len(ports)==887)
    landings={};localbuf=[];external=[]
    for r,z in zip(schedule,data['rows']):
        pin,level,x,y,scope,phy,label=z
        check((pin,level,x,y)==(r['terminal'],int(r['gds_layer']),int(r['x_nm']),int(r['y_nm'])),r,z)
        if pin in ports:
            expected=landing_variant(pin,ports[pin],x,y)
            seen.add(pin)
            external.append((pin,phy))
        elif pin=='inverter_interstage':
            check(scope==HD+'buf_16' and label.startswith('$') and phy and r['net']=='u_resetbuf/internal','reset interstage',z)
            localbuf.append(z)
            continue
        else:
            inst,term,*end=pin.split('/')
            if term=='tie':
                check(inst in ('u_rsttap_l','u_rsttap_r') and level==65 and len(end)==0,z)
                # Reference connection is the identified tap rail in the schedule.
                expected=r['net']
                check(expected in (cells[inst]['VPWR'],cells[inst]['VGND']),z)
            else:expected=cells[inst][term]
            if inst=='mprj':landings[pin]=phy
        check(r['net']==expected and scope==FRAME and phy>0,'top landing',r,z,expected)
        top.add(pin+'@'+str((x,y)),expected,phy)
        names[phy]=expected
    check(len(external)==913 and seen==set(ports) and len(localbuf)==1 and len(landings)==298,len(external),set(ports)-seen,localbuf,len(landings))
    check(len(names)==347,len(names))
    contacts=readjson(pr/'core-contacts.json')
    check(len(contacts)==len(landings))
    core=Partition(CORE)
    for pin,level,x,y,scope,cluster,label in contacts:
        check(pin in landings and scope==CORE,pin)
        net=pin.split('/')[1]
        top_id=landings.pop(pin)
        check(top_id==top.forward[cells['mprj'][net]],net,top_id)
        core.add(pin,net,cluster)
    check(not landings and len(core.forward)==22 and set(core.forward)==set(cells['mprj']),len(landings),core.forward)
    return top,core,external,localbuf[0],cells

def local_names(z):
    d=defaultdict(dict)
    for c,i,name in rows(z/'nodes.tsv.gz'):
        check(int(i) not in d[c],c,i)
        d[c][int(i)]=name
    return d

def linkage(z,pr,p,intent):
    h=readjson(z/'hierarchy.json');cir=h['circuits']
    check(h['top']==FRAME and h['dbu_um']==.001,h['top'],h['roots'])
    check(not cir[FRAME]['devices'] and not cir[CORE]['devices'],'unexpected top device')
    check(cir[FRAME]['cells']==8 and cir[CORE]['cells']==246683,'placement population',cir[FRAME]['cells'],cir[CORE]['cells'])
    top,core,external,stage,frame_cells=pin_schedule(p,pr,intent)
    nets=local_names(z)
    check(nets[HD+'buf_16'][stage[5]]==stage[6],stage)
    bodies=readjson(pr/'bulk.json')
    projected={}
    for parent,gnd,t in [(CORE,'VSS',core),(FRAME,'vssd1',top)]:
        for name,entry in validate_parent(bodies[parent],t.forward[gnd]).items():
            check(projected.setdefault(name,entry)==entry,'different marker for shared cell',name)
    name_table={}
    local_ports={}
    for name,ids in h['cell_pin_order'].items():
        labels=[]
        if name not in SUPPLY_TERMINALS and name!=CORE:
            port={v:q for q,v in nets[name].items() if v and not v.startswith('$')}
            check(len(port)==sum(1 for v in nets[name].values() if v and not v.startswith('$')),name)
            if name in projected and 'VNB' not in port:
                port['VNB']=check_projection(name,projected[name])
            local_ports[name]=port
        for pin_id in ids:
            n,id_local=cir[name]['pins'][str(pin_id)]
            local=nets[name][id_local]
            if name in SUPPLY_TERMINALS:
                label='bridge-'+str(id_local)
            elif name==CORE:
                check(id_local in core.reverse,'unmapped core access',n,id_local,local)
                label=core.reverse[id_local]
            else:
                label=local
                check(label and not label.startswith('$') and label in local_ports[name],'anonymous child port',name,pin_id,n,local)
            labels.append(label)
        name_table[name]=labels
    check(set(core.forward)==set(name_table[CORE]),name_table[CORE])
    return h,top,core,bodies,external,nets,name_table,local_ports,frame_cells

def validate_bridge(kind,actual,pr,t):
    points=readjson(pr/'bridges.json')[kind]
    check(points.keys()==actual.keys() and len(points)==3,kind,points,actual)
    band_order=[z[0] for z in sorted(points.values(),key=lambda z:z[3])]
    rail=SUPPLY_TERMINALS[kind]
    other='vssd1' if rail=='vccd1' else 'vccd1'
    check(band_order==[rail,other,rail],kind,band_order)
    for pin,(net,cluster,x,y) in points.items():
        check(cluster==actual[pin]==t.forward[net],'metal bridge terminal mismatch',kind,pin,net,actual)
    return points

def placement(z):
    index={FRAME:{},CORE:{}}
    for parent,m,o,x,y,values in rows(z/'cells.tsv.gz'):
        key=slot(m,o,x,y)
        check(parent in index and key not in index[parent],'unexpected or duplicate placement',parent,key)
        index[parent][key]=values
    return index
def instance_links(key,values,labels,local,body):
    typ=key[0]
    actual=join_pin_map(typ,labels[typ],list(map(int,values.split(','))) if values else [])
    if typ in SUPPLY_TERMINALS or typ==CORE:return actual
    # Missing exports on truly isolated outputs are handled by the reference
    # at add() time. A reference-connected output without metal must fail.
    for pin in local[typ]:
        if pin not in actual and pin!='VNB':actual[pin]=0
    return combine_pins(key,local[typ],actual,body['cluster'])

def compare(p,intent,z,pr,dest):
    # The 246 device-level masters are checked by native.py and witness.py.
    # Here no S/D or pin permutation is allowed on cell boundaries.
    h,top,core,bodies,external,nets,labels,local,fc=linkage(z,pr,p,intent)
    phy=placement(z)
    output={};refused={}
    for parent,t in [(CORE,core),(FRAME,top)]:
        ref=audit(p,intent,parent)
        wires=phy[parent]
        floating=Counter()
        counted=Counter();marked=Counter()
        sram={}
        bridge={}
        total=0
        check(len(wires)==ref['instances'],parent,len(wires))
        for r,intended in group(intent/(parent+'.expected.gz')):
            if intended is None:continue
            name,kind,o,x,y=r
            key=kind,o,int(x),int(y)
            check(key in wires,'missing instance',parent,name,key)
            actual=instance_links(key,wires.pop(key),labels,local,bodies[parent])
            counted[kind]+=1
            if kind.startswith(MARKERS):marked[kind]+=1
            if kind in SUPPLY_TERMINALS:
                check(not intended and len(actual)==3 and len(nets[kind])==3,kind,intended,actual)
                bridge[kind]=validate_bridge(kind,actual,pr,t)
                for pin,i in actual.items():t.add(name+'/'+pin,bridge[kind][pin][0],i)
                continue
            check(actual.keys()==intended.keys(),'terminal list',name,key,actual.keys()-intended.keys(),intended.keys()-actual.keys())
            for pin,want in intended.items():
                if not want:floating[kind+'/'+pin]+=1
                t.add(name+'/'+pin,want,actual[pin])
            total+=len(intended)
            if kind==RAM:
                check(len(intended)==82 and intended['vdd']=='VDD' and intended['vss']=='VSS',name)
                sram[name]={i:[intended[i],actual[i]] for i in sorted(intended)}
            if total%250000==0:print(parent,total,flush=True)
        check(not wires and ref['masters']==counted and total==ref['terminals'] and t.nc==ref['unconnected'],'population mismatch',parent,total,len(wires))
        check(marked==bodies[parent]['markers'],'marker count',marked,bodies[parent]['markers'])
        set_actual={i for i in t.reverse if type(i)==int}
        missing=set(nets[parent])-set_actual
        invalid=set_actual-set(nets[parent])
        print(parent, t.stats(),'unmatched physical',len(missing),'unknown referenced clusters',len(invalid),flush=True)
        check(not missing and not invalid,'unaccounted metal clusters',parent,len(missing),[(q,nets[parent][q]) for q in list(missing)[:10]],list(invalid)[:4])
        if parent==CORE:
            check(len(sram)==13 and t.stats()['net_groups']==70678,'core coverage',t.stats(),len(sram))
            for name,pins in sram.items():
                a,b=pins['din[0]'],pins['din[1]']
                if a[0] and a[0]!=b[0]:
                    refused['crossed SRAM din[0:1]']=t.reject(name+'/din[0]',a[0],b[1])
                    break
            refused['open clock']=t.reject('mprj/clk_i','clk_i',None)
            refused['power short']=t.reject('mprj/VDD','VDD',t.forward['VSS'])
        else:
            check(len(bridge)==2 and t.stats()['net_groups']==347,'top groups')
            refused['inverted gpio_oeb[0]']=t.reject('gpio_oeb[0]','gpio_loopback_one[0]',t.forward['gpio_loopback_zero[0]'])
        output[parent]=dict(summary=t.stats(),expected=ref,unconnected_counts=floating,sram_ports=sram,power_bridges=bridge,
                       unique_physical_clusters=len(set_actual),via_occurrences=h['circuits'][parent]['vias'],
                       checked_well_markers=bodies[parent]['total'],checked_device_masters=len(local))
        print(parent,'PASS',len(counted),'cell types',total,'pins',len(set_actual),'clusters',flush=True)
    check(len(refused)==4,'required controls',list(refused))
    out=dict(passed=True,by_circuit=output,negative_controls=refused,
             gds=sha(p/'gds'/(FRAME+'.gds')),geometry_pin_checks=1236,core_contacts=298,
             labels=len(external),auxiliary_islands=22,top_logical_nets=len(top.forward)-22,
             bulk_assumption='Shared SKY130 p-substrate on l9. Taps and connected rails checked separately.',
             physical_input_sha256={f.name:sha(f) for f in [z/'nodes.tsv.gz',z/'cells.tsv.gz',z/'hierarchy.json',pr/'bulk.json',pr/'core-contacts.json',pr/'landings.json',pr/'bridges.json']})
    dest.write_text(json.dumps(out,sort_keys=True,indent=1)+'\n',encoding='utf8')
    print('PASS hierarchical pin partition and injected faults',list(refused))
    return out
if __name__=='__main__':compare(*map(Path,sys.argv[1:6]))
