"""Cross-check the PG-aware ODB netlist, routing, extracted RC, PDN endpoints and verification reports."""
import csv, json, re, hashlib
from collections import defaultdict, Counter
from pathlib import Path
from xml.etree import ElementTree as ET
TOP='openframe_project_wrapper'
def load(f):
    return json.loads(Path(f).read_text())
rt=load('routing.json')
phys=load('connectivity.json')
stream=load('stream.json')
mem=load('sram22_xor.json')
gl=load('odb_export.json')['modules'][TOP]
rtl=load('elaborated.json')['modules'][TOP]
def flat(name,bits):
    for i,bit in enumerate(bits):
        assert isinstance(bit,int)
        yield (name if len(bits)==1 else f'{name}[{i}]'),bit
def partition(mod):
    terms=defaultdict(list)
    for n,w in mod['ports'].items():
        for port,bit in flat(n,w['bits']):terms[bit].append(('pin',port,w['direction']))
    for name,cell in mod['cells'].items():
        if name not in rtl['cells']:continue
        for pin,bits in cell['connections'].items():
            for port,bit in flat(pin,bits):terms[bit].append((name,port,cell['port_directions'][pin]))
    return sorted(tuple(sorted(v)) for v in terms.values())
assert partition(rtl)==partition(gl) and len(partition(gl))==325
assert all(gl['cells'][name]['type']==c['type'] for name,c in rtl['cells'].items())
assert set(gl['cells'])==set(rt['components'])
for inst,cell in gl['cells'].items():
    assert cell['type']==rt['components'][inst][0]
    for pin in ['VPWR','VPB','VGND','VNB']:
        if pin in cell['connections']:
            assert cell['connections'][pin]==gl['ports']['vccd1' if pin in ('VPWR','VPB') else 'vssd1']['bits']
assert set(gl['cells'])-set(rtl['cells'])=={'u_rsttap_l','u_rsttap_r','u_rstfill_l','u_rstfill_r'}

# Check every resistor tree from the real extractor, also for a branch ending
# on a nonterminal node. The inactive single-pin signal nets have no wires.
spef=Path(TOP+'.spef').read_text()
assert '*C_UNIT 1 PF' in spef and '*R_UNIT 1 OHM' in spef
names=dict(re.findall(r'^\*(\d+) (\S+)',spef,re.M))
def expand(n):
    return re.sub(r'^\*(\d+)',lambda m:names[m[1]],n)
report={}
seen=set()
for block in spef.split('*D_NET ')[1:]:
    name=expand(block.split()[0])
    cap=float(block.split()[1])
    assert name not in seen and cap>0
    seen.add(name)
    pins={expand(v) for v in re.findall(r'^\*[IP] (\S+) [IO]',block,re.M)}
    expected={p for p,v in rt['net_assignment'].items() if p in rt['pins'] and v==name}
    if name in rt['macro_ports']:expected.add('mprj:'+rt['macro_ports'][name])
    if name=='resetb_l':expected.add('u_resetbuf:A')
    if name=='rst_buf_n':expected.add('u_resetbuf:X')
    assert pins==expected,(name,pins,expected)
    neighbors=defaultdict(set)
    resist=0
    for line in block.split('*RES')[1].split('*END')[0].splitlines():
        if not line.strip(): continue
        _,a,b,r=line.split()
        a,b=expand(a),expand(b)
        assert float(r)>=0 and a!=b
        resist+=float(r)
        neighbors[a].add(b)
        neighbors[b].add(a)
    done=set()
    todo=[next(iter(neighbors))]
    while todo:
        n=todo.pop()
        if n not in done:done.add(n);todo.extend(neighbors[n]-done)
    assert done==set(neighbors) and pins<=done
    assert not [p for p in neighbors if len(neighbors[p])==1 and p not in pins],name
    assert sum(map(len,neighbors.values()))==2*(len(neighbors)-1)
    if not name.startswith('gpio_loopback'):
        assert len(pins)==2
        report[name]=[name,' | '.join(sorted(pins)),rt['wire_nm'][name]/1000,round(resist,5),cap]
assert seen==set(rt['wire_nm']) and len(seen)==109 and len(report)==21
assert report['resetb_l'][-1]<.05
with Path('io_rc.csv').open('w',newline='') as f:
    csv.writer(f).writerows([['wrapper_net','terminals','length_um','series_R_ohm','wire_C_pF'],*[report[k] for k in sorted(report)]])

# Endpoints of every M4/M5 power segment terminate on a via landing,
# a same-supply taper to a core rail, or the actual LEF contact.
deftext=Path(TOP+'.def').read_text()
special=deftext.split('SPECIALNETS 14 ;')[1].split('END SPECIALNETS')[0]
pg_ends=Counter()
for n in ['vccd1','vssd1']:
    raw=special.split('    - '+n+' ')[1].split(';')[0]
    vias=defaultdict(list)
    wires=[]
    for z,w,x,y,u,v in re.findall(r'met([45]) (\d+) \+ SHAPE \w+ \( (\d+) (\d+) \) \( (\d+) (\d+) \)',raw):
        wires.append(tuple(map(int,(z,w,x,y,u,v))))
    for x,y,nr,nc in re.findall(r'met4 0 \+ SHAPE STRIPE \( (\d+) (\d+) \) MORPH_PG_(\d+)x(\d+)',raw):
        x,y,nr,nc=map(int,(x,y,nr,nc))
        vx=10000 if nc==12 else 3200
        vy=10000 if nr==12 else 3200
        vias[4,x].append((y-vy,y+vy))
        vias[5,y].append((x-vx,x+vx))
    assert len(wires)>300 and len(vias)>100
    for layer,width,x,y,u,v in wires:
        assert (x==u and layer==4) or (y==v and layer==5)
        axis=x if layer==4 else y
        key=(layer,axis)
        ends=[y,v] if layer==4 else [x,u]
        for e in ends:
            if any(a<=e<=b for a,b in vias[key]):
                pg_ends['landing']+=1
            elif layer==5 and any(ll==5 and ww!=width and yy==y and xx<=e<=uu for ll,ww,xx,yy,uu,vv in wires):
                pg_ends['taper']+=1
            elif layer==5 and width==1600:
                ok=False
                with Path('power_access.csv').open() as f:
                    for p in csv.DictReader(f):
                        if p['macro_pin']!=('VDD' if n=='vccd1' else 'VSS'):continue
                        if int(p['x0_nm'])+1250000<=e<=int(p['x1_nm'])+1250000 and int(p['y0_nm'])+950000<=y<=int(p['y1_nm'])+950000:
                            ok=True
                            break
                assert ok,(n,e,y)
                pg_ends['core']+=1
            else:raise AssertionError(('supply endpoint',n,layer,width,e,axis))
assert pg_ends['core']==278 and pg_ends['taper']==556
assert not (phys['opens'] or phys['shorts'] or phys['unprobed_clusters'])
assert phys['physical_probes']==1236 and phys['supply_probes']=={'vccd1':151,'vssd1':153}
assert mem['top_labels']==1480 and mem['mask_pairs']==40 and mem['mask_xor_nm2']==0
assert mem['normalized_wrapper_sha256']==stream['wrapper_gds_sha256']==phys['gds_sha256']
assert mem['original_wrapper_sha256']==stream['hier_gds_sha256']
drc=ET.parse('shell_drc.lyrdb').getroot()
assert drc.find('items') is not None and len(drc.findall('.//category'))>100
violations=len(drc.findall('.//item'))
assert violations==0,violations
arc=Path('antenna_projection.log').read_text()
assert '[INFO ANT-0002] Found 0 net violations.' in arc
assert '[INFO ANT-0001] Found 0 pin violations.' in arc
assert '(VIOLATED)' not in Path('projected_antenna.rpt').read_text()
assert len(rt['signal_via3'])==10 and sum(rt['signal_via3'].values())==20
joint=Path('antenna_joint.log').read_text()
assert '[INFO ANT-0002] Found 0 net violations.' in joint and '[INFO ANT-0001] Found 0 pin violations.' in joint
joint_data=Path('joint_antenna.rpt').read_text()
assert '(VIOLATED)' not in joint_data
paths=joint_data.split('Net: ')[1:]
assert len(paths)==12 and all('Pin:' in s for s in paths)
assert all('Layer: met4' in s and 'Layer: via3' in s for s in paths if s.split()[0] in rt['signal_via3'])
out={'joint_antenna_scope':'all 11 receiver routes plus resetb_l including the target cells, antenna diodes and CTS NDR, no pad-frame diffusion',
     'joint_antenna_nets':len(paths),'joint_antenna_violations':0,'projected_antenna_violations':0,'projected_antenna_scope':'core terminal gate/diffusion areas projected to the wrapper, no pad diffusion, no internal core metal',
     'met4_jumpers':len(rt['signal_via3']),'wrapper_gds_sha256':stream['wrapper_gds_sha256'],'core_gds_sha256':stream['core_gds_sha256'],
     'rtl_odb_partition_match':True,'partition_nets':len(partition(gl)),'io_ports':rt['pin_count'],
     'rc_trees_checked':len(seen),'nonterminal_signal_ends':0,'M4_M5_supply_endpoints':dict(pg_ends),
     'wire_only_resetb_l_pF':report['resetb_l'][-1],'wire_only_rst_buf_n_pF':report['rst_buf_n'][-1],
     'shell_drc_FEOL_BEOL_OFFGRID':violations,'shell_drc_scope':'wrapper and HD row and both supply bridges, without the core',
     'physical_probes':phys['physical_probes'],'electrical_groups':phys['extracted_clusters'],
     'unmapped_clusters':0,'opens':0,'shorts':0,'sram_master_layer_pairs':mem['mask_pairs'],'sram_master_xor_nm2':0}
Path('audit.json').write_text(json.dumps(out,indent=2)+'\n')
print('PASS: powered ODB netlist matches elaborated RTL, 109 connected RC trees, no hanging signal branches.')
print('Checked M4/M5 endpoints',dict(pg_ends),'Shell DRC items',violations)
