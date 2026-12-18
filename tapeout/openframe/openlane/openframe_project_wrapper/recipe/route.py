"""Deterministic channel routing of the fixed OpenFrame/MorphCore interface (all dimensions nm)."""
from pathlib import Path
from collections import defaultdict, Counter
import re, json, csv, os, hashlib

ROOT = Path('/t')
P = ROOT / 'upstream/openframe_user_project'
I = ROOT / 'integration'
CORE = Path(os.getenv('CORE_DIR','/t/baseline'))
TOP = 'openframe_project_wrapper'
gold = ROOT / 'handoff_20261215/verification/golden/def' / (TOP+'.def')
fixed = P / 'openlane' / TOP / 'fixed_dont_change' / (TOP+'.def')
X,Y=3166630,4766630
L,B,R,T=1250000,950000,2970000,2870000

def nm(s):
    return int(round(float(s)*1000))

def ports(data):
    for name, port in data.items():
        bits=port['bits'] if isinstance(port,dict) else port
        for ix,bit in enumerate(bits):
            assert isinstance(bit,int),name
            yield (name if len(bits)==1 else f'{name}[{ix}]'),bit

def template(path):
    src=path.read_text()
    assert re.search(r'DIEAREA\s+\( 0 0 \) \( 3166630 4766630 \)',src)
    defs={}
    repeat=[]
    for s in re.findall(r'^\s*-\s+([^;]+);',src.split('PINS 917 ;',1)[1].split('END PINS',1)[0],re.M):
        n=s.split()[0]
        coords=re.findall(r'LAYER\s+(met\d)\s+\( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)\s+\+ (?:PLACED|FIXED) \( (-?\d+) (-?\d+) \) N',s)
        assert coords,n
        points=[]
        for layer,*nums in coords:
            x0,y0,x1,y1,x,y=map(int,nums)
            points.append((layer,x+x0,y+y0,x+x1,y+y1))
        if n in defs:
            if sorted(defs[n])==sorted(points):
                repeat.append(n)
            elif n.startswith("v"):
                points=defs[n]+points
            else:
                raise AssertionError(n)
        defs[n]=points
    return defs,repeat

pins,duplicates=template(fixed)
assert len(pins)==887 and len(duplicates)==4
if gold.exists():
    other,_=template(gold)
    assert {k:sorted(v) for k,v in other.items()}=={k:sorted(v) for k,v in pins.items()}
mod=json.loads(Path('elaborated.json').read_text())['modules'][TOP]
bits=dict(ports(mod['ports']))
assert set(bits)==set(pins)
bybit=defaultdict(list)
for n,bit in bits.items():
    bybit[bit].append(n)
def direction(n):
    return mod['ports'][n.split('[')[0]]['direction'].upper()
def is_pg(n):
    return n.startswith('v')
def use(n):
    return ('GROUND' if n.startswith(('vs',)) else 'POWER') if is_pg(n) else 'SIGNAL'
netmap={}
for bit,bb in bybit.items():
    primary=bb if len(bb)==1 else [p for p in bb if p.startswith('gpio_loopback_')]
    assert len(primary)==1,bb
    for p in bb:
        netmap[p]=primary[0]
    if len(bb)>1:
        assert all(p.split('[')[1]==primary[0].split('[')[1] for p in bb)
        assert all(direction(p)=='OUTPUT' for p in bb if p!=primary[0])
cells=mod['cells']
assert set(cells)=={'mprj','vccd1_connection','vssd1_connection','u_resetbuf'}
assert cells['u_resetbuf']['type']=='sky130_fd_sc_hd__buf_16'
bf=cells['u_resetbuf']['connections']
assert all(bf[port]==[bits[net]] for port,net in [('A','resetb_l'),('VPWR','vccd1'),('VPB','vccd1'),('VGND','vssd1'),('VNB','vssd1')])
assert bf['X']==cells['mprj']['connections']['rst_ni'] and len(bf['X'])==1
assert bf['X'][0] not in bybit
bybit[bf['X'][0]]=['rst_buf_n']
netmap['rst_buf_n']='rst_buf_n'
macro={netmap[bybit[bit][0]]:pin for pin,bit in ports(cells['mprj']['connections'])}
pinmap={row['wrapper_port']:row for row in csv.DictReader((I/'pin-map.csv').open())}
assert macro=={('rst_buf_n' if n=='resetb_l' else n):p['macro_port'] for n,p in pinmap.items()} and len(macro)==22
components={}
for line in (I/'macro.cfg').read_text().splitlines():
    name,x,y,orientation=line.split()
    assert orientation=='N'
    components[name]=[cells[name]['type'],nm(x),nm(y)]
row_y=54400
buf_x=549700
row_start=buf_x-1380
row_end=buf_x+10120+1380
assert row_start%460==row_y%2720==0
for inst,cell,x in [('u_rstfill_l','fill_2',row_start),('u_rsttap_l','tapvpwrvgnd_1',buf_x-460),
                    ('u_resetbuf','buf_16',buf_x),('u_rsttap_r','tapvpwrvgnd_1',buf_x+10120),
                    ('u_rstfill_r','fill_2',buf_x+10580)]:
    components[inst]=['sky130_fd_sc_hd__'+cell,x,row_y]
assert components['mprj']==['morphcore_soc',L,B]
assert components['vccd1_connection'][1:]==[3122515,4327510]
assert components['vssd1_connection'][1:]==[3122515,2088510]

# The frozen macro has M5 rails at 27.2 um pitch per net, terminated inside its boundary.
# Expose a 1.6 um access square at both ends of each existing rail. Only the integration
# abstract changes; no editing, flattening or regenerated stream data for the core.
rails={'VDD':[],'VSS':[]}
with (CORE/'6_final.def').open() as f:
    for line in f:
        if line.startswith('SPECIALNETS '): break
    for line in f:
        if line.startswith('END SPECIALNETS'): break
        if re.match(r'^\s*-\s+',line): current=line.split()[1]
        m=re.search(r'met5\s+1600 \+ SHAPE STRIPE \( (\d+) (\d+) \) \( (\d+) (\d+) \)',line)
        if m:
            a,y,c,d=map(int,m.groups())
            if c-a>1500000:
                assert y==d and current in rails
                rails[current].append((a,y,c))
assert [len(rails[n]) for n in ('VDD','VSS')]==[69,70]
lef=(I/'morphcore_soc.lef').read_text()
access=[]
for pg,rows in rails.items():
    squares=[]
    for a,y,c in rows:
        assert 0<a<c<R-L and 800<y<T-B-800
        for side,x in (('left',a),('right',c-1600)):
            box=(x,y-800,x+1600,y+800)
            access.append([pg,side,*box])
            squares.append("        RECT "+" ".join(f'{val/1000:.3f}' for val in box)+" ;")
    lef=re.sub(r'(?s)(  PIN '+pg+r'\n.*?LAYER met5 ;\n).*?(\n    END\n  END '+pg+r'\n)',lambda m:m[1]+'\n'.join(squares)+m[2],lef)
Path('morphcore_soc.lef').write_text(lef)
with Path('power_access.csv').open('w',newline='') as f:
    csv.writer(f).writerows([['macro_pin','edge','x0_nm','y0_nm','x1_nm','y1_nm'],*access])

def anchor(p):
    assert len(pins[p])==1
    layer,x0,y0,x1,y1=pins[p][0]
    if layer=='met3':
        assert x0<0 or x1>X
        return (150 if x0<0 else X-150,(y0+y1)//2)
    assert layer=='met2' and (y0<0 or y1>Y)
    return ((x0+x1)//2,140 if y0<0 else Y-140)

routes=defaultdict(list)
lengths=defaultdict(int)
vias=defaultdict(int)
# Segment breakpoints coincide with pin centers inside the die and with every via.
def segment(n,a,b):
    x,y=a;u,v=b
    assert (x==u) != (y==v),(n,a,b)
    assert all(z%5==0 for z in (x,y,u,v)),(n,a,b)
    layer='met2' if x==u else 'met3'
    routes[n].append(f'{layer} ( {x} {y} ) ( {u} {v} )')
    lengths[n]+=abs(u-x)+abs(v-y)
def corner(n,a):
    x,y=a
    routes[n].append(f'met2 ( {x} {y} ) M2M3_PR')
    vias[n]+=1
def polyline(n,pts):
    for a,b in zip(pts,pts[1:]):
        segment(n,a,b)
    for p in pts[1:-1]:
        corner(n,p)

for bit,group in bybit.items():
    if len(group)<2: continue
    n=netmap[group[0]]
    assert n.startswith('gpio_loopback_')
    offset=4700 if '_zero' in n else 8100
    stops=[]
    for p in group:
        x,y=anchor(p)
        if pins[p][0][0]=='met3':
            via=(offset if x<X//2 else X-offset,y)
        else:
            via=(x,offset if y<Y//2 else Y-offset)
        segment(n,(x,y),via)
        corner(n,via)
        stops.append(via)
    for a,b in zip(sorted(stops),sorted(stops)[1:]): segment(n,a,b)

# Break the long M3 conductor at the gate end. The short M4 jump is in
# the clearance next to the fixed macro, clear of every M4 power stripe.
jumpers=Counter()
def path(n,pts,layers):
    assert len(pts)==len(layers)+1
    for j,((x,y),(u,v),layer) in enumerate(zip(pts,pts[1:],layers)):
        assert (x==u)!=(y==v) and all(z%5==0 for z in [x,y,u,v])
        assert layer in ('3','4') or x==u
        routes[n].append(f'met{layer} ( {x} {y} ) ( {u} {v} )')
        lengths[n]+=abs(u-x)+abs(v-y)
        if j and layer!=layers[j-1]:
            change={layers[j-1],layer}
            if change=={'2','3'}:corner(n,(x,y))
            else:
                assert change=={'3','4'}
                routes[n].append(f'met3 ( {x} {y} ) M3M4_PR')
                jumpers[n]+=1

# Vertical M3 channels are placed in gaps between M4 rails to limit inter-layer coupling.
# M2 is confined to short crossovers and bottom/top pin escapes.
east={0:2996000,2:3004000,3:3012000,5:3036000,6:3044000,
      7:3118000,8:3092000,9:3084000,10:3076000,11:3052000,12:3044000,
      13:3036000,14:3012000,15:3004000,16:2996000}
for n,p in pinmap.items():
    if is_pg(n): continue
    x,y=anchor(n)
    u=L+(nm(p['x_min_um'])+nm(p['x_max_um']))//2
    v=B+(nm(p['y_min_um'])+nm(p['y_max_um']))//2
    if p['layer']=='met2':
        # UART TX: inner M2 begins at y=340 nm. A 140 nm-wide wire ending at
        # y=415 nm reaches 485 nm with its square end, exactly inside the port.
        v=B+(415 if p['macro_port']=='uart_tx_o' else 240)
    if n=='resetb_l':
        z=2973000
        ax,ay=buf_x+1260,row_y+1175
        bx,by=buf_x+7400,row_y+1530
        assert x==ax
        path(n,[(x,y),(ax,ay)],'2')
        for net,px,py in [(n,ax,ay),('rst_buf_n',bx,by)]:
            routes[net].append(f'li1 ( {px} {py} ) L1M1_PR')
            routes[net].append(f'met1 ( {px} {py} ) M1M2_PR')
        path('rst_buf_n',[(bx,by),(bx,20000),(z,20000),(z,1215000),(z,1235000),(z,v),(2972100,v),(2970700,v),(u,v)],'23323343')
        continue
    idx=int(n.split('[')[1][:-1])
    if idx in (36,37):
        z=640000 if idx==36 else 680000
        path(n,[(x,y),(z,y),(z,v),(1244000,v),(1247200,v),(u,v)],'33343')
    elif idx==39:
        path(n,[(x,y),(x,35000),(x,860000),(2124000,860000),(2124000,937000),(2128000,937000),(2131000,937000),(u,937000),(u,v)],'23323432')
    elif idx==40:
        h=750000
        path(n,[(x,y),(x,35000),(x,h),(u,h),(u,v)],'2332')
    elif idx==0:
        z=east[idx]
        path(n,[(x,y),(z,y),(z,v),(u,v)],'333')
    elif idx in (15,16):
        z=east[idx]
        h=4650000 if idx==15 else 4620000
        path(n,[(x,y),(x,h),(z,h),(z,1920000),(z,v),(u,v)],'23323')
    else:
        z=east[idx]
        h=1700000 if idx<7 else 1920000
        if idx in (2,3,5,6,7,8):
            # GPIO 3 joins the long M3 input of hold14702. End the existing M4 jump
            # 0.70 um east of the core to leave 0.60 um less M3 at its receiving pin.
            gate_side=2970700 if idx==3 else 2971300
            path(n,[(x,y),(z,y),(z,h),(z,v),(2973800,v),(gate_side,v),(u,v)],'332343')
        else:
            path(n,[(x,y),(z,y),(z,h),(z,v),(u,v)],'3323')
assert len(routes)==109 and len(jumpers)==10 and set(jumpers.values())=={2}

# M4/M5 ring coordinates include the original template's M3-via3 feed cells.
# All mesh crossings of the same supply receive a dense via4 array.
pdn=defaultdict(list)
cut_counts=Counter()
viadefs={}
def wire(n,layer,width,p,q,shape='STRIPE'):
    x,y=p;u,v=q
    assert (x==u)!=(y==v)
    pdn[n].append(f'met{layer} {width} + SHAPE {shape} ( {x} {y} ) ( {u} {v} )')
def stitch(n,x,y,w,h):
    nr,nc=h//1600,w//1600
    vname=f'MORPH_PG_{nr}x{nc}'
    ex=(w-nc*1600+800)//2
    ey=(h-nr*1600+800)//2
    viadefs[vname]=f'+ VIARULE M4M5_PR + CUTSIZE 800 800 + LAYERS met4 via4 met5 + CUTSPACING 800 800 + ENCLOSURE {ex} 190 310 {ey} + ROWCOL {nr} {nc}'
    pdn[n].append(f'met4 0 + SHAPE STRIPE ( {x} {y} ) {vname}')
    cut_counts[n]+=nr*nc

for n,pg,xlo,xhi,ylo,yhi,off in [
    ('vccd1','VDD',34020,3132620,34800,4730640,0),
    ('vssd1','VSS',11620,3155020,12400,4753040,9600)]:
    columns=[]
    rows=[]
    def column(x,w,lo,hi):
        wire(n,4,w,(x,lo),(x,hi),'RING' if w==20000 else 'STRIPE')
        columns.append((x,w,lo,hi))
    def row(y,h,lo,hi):
        wire(n,5,h,(lo,y),(hi,y),'RING' if h==20000 else 'STRIPE')
        rows.append((y,h,lo,hi))
    for x in [xlo,xhi]: column(x,20000,ylo-10000,yhi+10000)
    for y in [ylo,yhi]: row(y,20000,xlo-10000,xhi+10000)
    outside=[y for y in range(63630+off,4714000,40000) if not B-16000<y<T+16000]
    last_south=max(y for y in outside if y<B)
    first_north=min(y for y in outside if y>T)
    for x in range(58450+off,3110000,40000):
        if L-9000<x<R+9000:
            column(x,6400,ylo-10000,last_south+3200)
            column(x,6400,first_north-3200,yhi+10000)
        else:
            column(x,6400,ylo-10000,yhi+10000)
    for y in outside:
        row(y,6400,xlo-10000,xhi+10000)
    for a,y,c in rails[pg]:
        y+=B
        row(y,6400,xlo-10000,L-6400)
        row(y,6400,R+6400,xhi+10000)
        wire(n,5,1600,(L-8000,y),(L+a+1600,y))
        wire(n,5,1600,(L+c-1600,y),(R+8000,y))
    for x,w,ya,yb in columns:
        for y,h,xa,xb in rows:
            if xa<=x-w//2 and x+w//2<=xb and ya<=y-h//2 and y+h//2<=yb:
                stitch(n,x,y,w,h)

# Four M1-M4 stacks on each rail connect the local HD row directly into the existing M4 mesh.
# At each end a tap and spacer close the well, implant, and abutment geometry.
for n,x,y in [('vccd1',538450,row_y+2720),('vssd1',548050,row_y)]:
    wire(n,1,480,(x-1200,y),(row_end,y))
    for layer in [2,3]:
        wire(n,layer,480,(x-1200,y),(x+1200,y))
    for off in [-900,-300,300,900]:
        for lower,vn in [(1,'M1M2_PR'),(2,'M2M3_PR'),(3,'M3M4_PR')]:
            pdn[n].append(f'met{lower} 0 + SHAPE STRIPE ( {x+off} {y} ) {vn}')
def defn():
    yield 'VERSION 5.8 ;\nDIVIDERCHAR "/" ;\nBUSBITCHARS "[]" ;'
    yield f'DESIGN {TOP} ;\nUNITS DISTANCE MICRONS 1000 ;\nDIEAREA ( 0 0 ) ( {X} {Y} ) ;'
    yield f'ROW reset_row unithd {row_start} {row_y} N DO {(row_end-row_start)//460} BY 1 STEP 460 0 ;'
    for layer,dx,dy in [('li1',460,340),('met1',340,340),('met2',460,460),('met3',680,680),('met4',920,920),('met5',3400,3400)]:
        for axis,dim,step in [('X',X,dx),('Y',Y,dy)]:
            yield f'TRACKS {axis} {step//2} DO {dim//step} STEP {step} LAYER {layer} ;'
    yield f'VIAS {len(viadefs)} ;'
    for k,v in viadefs.items():
        yield f'    - {k} {v} ;'
    yield 'END VIAS'
    yield f'COMPONENTS {len(components)} ;'
    for name,(master,x,y) in components.items():
        yield f'    - {name} {master} + FIXED ( {x} {y} ) N ;'
    yield 'END COMPONENTS'
    yield f'PINS {len(pins)} ;'
    for name,rects in sorted(pins.items()):
        sp=' + SPECIAL' if is_pg(name) else ''
        opts=[f'    - {name} + NET {netmap[name]}{sp} + DIRECTION {direction(name)} + USE {use(name)}']
        for l,x0,y0,x1,y1 in rects:
            x=(x0+x1)//2;y=(y0+y1)//2
            opts.append(f'      + PORT\n        + LAYER {l} ( {x0-x} {y0-y} ) ( {x1-x} {y1-y} )\n        + PLACED ( {x} {y} ) N')
        yield '\n'.join(opts)+' ;'
    yield 'END PINS'
    for sect,pg,data in [('SPECIALNETS',True,pdn),('NETS',False,routes)]:
        nets=sorted({n for n in netmap.values() if is_pg(n)==pg})
        yield f'{sect} {len(nets)} ;'
        for n in nets:
            head=' '.join(f'( PIN {s} )' for s in bybit[bits[n]]) if n in bits else ''
            if n in ['vccd1','vssd1']:
                pgpin,body=('VPWR','VPB') if n=='vccd1' else ('VGND','VNB')
                for inst,(master,_,_) in components.items():
                    if not master.startswith('sky130_fd_sc_hd__'):continue
                    head+=f' ( {inst} {pgpin} )'
                    if 'tapvpwrvgnd' not in master: head+=f' ( {inst} {body} )'
            if n=='resetb_l': head+=' ( u_resetbuf A )'
            if n=='rst_buf_n':head+=' ( u_resetbuf X )'
            if n in macro: head+=f' ( mprj {macro[n]} )'
            route=''
            if n in data: route='\n      + ROUTED '+'\n      NEW '.join(data[n])
            yield f'    - {n} {head} + USE {use(n)}{route} ;'
        yield f'END {sect}'
    yield 'END DESIGN'
Path('routed.def').write_text('\n'.join(defn())+'\n')
def hashfile(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
metadata={'template':hashfile(fixed),'golden_template':hashfile(gold) if gold.exists() else None,
          'duplicate_records':duplicates,'pin_count':len(pins),'pin_shapes':sum(map(len,pins.values())),
          'pins':pins,'net_assignment':netmap,'macro_ports':macro,'components':components,
          'power_straps':{n:len(rows) for n,rows in rails.items()},'power_accesses':len(access),
          'via4_counts':dict(cut_counts),'signal_vias':dict(vias),'signal_via3':dict(jumpers),'wire_nm':dict(lengths)}
Path('routing.json').write_text(json.dumps(metadata,indent=2,sort_keys=True)+'\n')
print('User ports',len(pins),'physical shapes',metadata['pin_shapes'],'unique nets',len(bybit),'routed signals',len(routes),'power accesses',len(access),'via4',cut_counts)
