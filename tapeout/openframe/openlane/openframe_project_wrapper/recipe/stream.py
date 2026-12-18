"""Stream actual OpenROAD DEF routing onto the locked OpenFrame I/O boundary, preserving hierarchy."""
import pya as k
from pathlib import Path
import os,json,hashlib,sys
sys.stdout.reconfigure(line_buffering=True)
from collections import Counter

TOP='openframe_project_wrapper'
CORE=Path(os.getenv('CORE_DIR','/t/baseline'))
pd='/OpenROAD-flow-scripts/flow/platforms/sky130hd'
ref='/t/upstream/openframe_user_project'
gold=Path('/t/handoff_20261215/verification/golden/gds/openframe_project_wrapper_empty.gds')
meta=json.loads(Path('routing.json').read_text())
tech=k.Technology()
tech.load(pd+'/sky130hd.lyt')
opt=tech.load_layout_options
cfg=opt.lefdef_config
cfg.lef_files=[pd+'/lef/sky130_fd_sc_hd.tlef',pd+'/lef/sky130_fd_sc_hd_merged.lef',str(Path('morphcore_soc.lef').resolve()),ref+'/lef/vccd1_connection.lef',ref+'/lef/vssd1_connection.lef']
cfg.read_lef_with_def=False
opt.lefdef_config=cfg
d=k.Layout()
d.read(TOP+'.def',opt)
t=d.cell(TOP)
assert d.dbu==.001 and t is not None
print('DEF input',t.name,d.dbu,d.cells(),t.bbox())
counts=Counter(i.cell.name for i in t.each_inst())
print('DEF instances',counts)
for idx in d.layer_indices():
    if not t.shapes(idx).is_empty():print(d.get_info(idx),t.shapes(idx).size())
assert {m:n for m,n in counts.items() if not m.startswith('VIA_')}==Counter(x[0] for x in meta['components'].values())
for name,(master,x,y) in meta['components'].items():
    inst=next(i for i in t.each_inst() if i.cell.name==master and i.trans==k.Trans(x,y))
    assert inst.trans==k.Trans(x,y),(name,inst.trans)
    inst.delete()
assert all(i.cell.name.startswith('VIA_') for i in t.each_inst())
t.flatten(1,False)
assert not list(t.each_inst())

# Omit LEF placeholders. Only real routing shapes and contacts from the final DEF are retained.
# The pin, label and boundary geometry is imported from the verified empty OpenFrame GDS.
layout=k.Layout()
layout.dbu=.001
top=layout.create_cell(TOP)
original=k.Layout()
original.read(str(gold))
boundary=original.top_cell()
assert original.dbu==.001 and boundary.name==TOP
checks={'golden_sha256':hashlib.sha256(gold.read_bytes()).hexdigest()}
for layer in [69,70]:
    def area(boxes):
        r=k.Region()
        for xy in boxes: r.insert(k.Box(*xy))
        return r.merged()
    expected=area([b[1:] for shapes in meta['pins'].values() for b in shapes if int(b[0][-1])+67==layer])
    golden=k.Region(boundary.shapes(original.layer(layer,16))).merged()
    imported=k.Region(t.shapes(d.layer(layer,16))).merged()
    assert (expected^golden).is_empty(),('Golden GDS mismatch',layer,(expected^golden).size())
    assert (expected^imported).is_empty(),('DEF pin mismatch',layer,(expected^imported).size())
    labels={}
    for sh in boundary.shapes(original.layer(layer,5)).each():
        a=sh.text
        labels[(a.string,a.x,a.y)]=a
    desired={(n,(b[1]+b[3])//2,(b[2]+b[4])//2) for n,boxes in meta['pins'].items() for b in boxes if int(b[0][-1])+67==layer}
    assert set(labels)==desired,(layer,set(labels)^desired)
    for a in labels.values():top.shapes(layout.layer(layer,5)).insert(a)
    top.shapes(layout.layer(layer,16)).insert(golden)
    top.shapes(layout.layer(layer,20)).insert(golden)
    checks[f'met{layer-67}_pin_count']=len(labels)
for l,dt in [(81,14),(235,4)]:
    top.shapes(layout.layer(l,dt)).insert(boundary.shapes(original.layer(l,dt)))
for idx in d.layer_indices():
    info=d.get_info(idx)
    layer,dt=info.layer,info.datatype
    if t.shapes(idx).is_empty() or (layer,dt)==(235,4) or dt in (5,16): continue
    assert (layer,dt) in [(67,20),(67,44),(68,20),(68,44),(69,20),(69,44),(70,20),(70,44),(71,20),(71,44),(72,20)],(layer,dt)
    r=k.Region(t.shapes(idx))
    r.remove_properties()
    if dt==20:
        r.merge()
    if dt==44:
        actual=r.size()
        expected={67:2,68:10,69:sum(meta['signal_vias'].values())+8,70:8+sum(meta['signal_via3'].values()),71:sum(meta['via4_counts'].values())}[layer]
        assert actual==expected,(layer,actual,expected)
    top.shapes(layout.layer(layer,dt)).insert(r)
    checks[f'{layer}/{dt}']=r.size()
    print('ROUTING',layer,dt,r.size())
for n in ['vccd1_connection','vssd1_connection']:
    layout.read(ref+'/gds/'+n+'.gds')
    _,x,y=meta['components'][n]
    top.insert(k.CellInstArray(layout.cell(n).cell_index(),k.Trans(x,y)))
# This isolated routing view is only an intermediate for wrapper-specific BEOL checking.
opts=k.SaveLayoutOptions()
opts.gds2_write_timestamps=False
hd=k.Layout()
hd.read(pd+'/gds/sky130_fd_sc_hd.gds')
def add_row(destination,design):
    for key,(master,x,y) in meta['components'].items():
        if not master.startswith('sky130_fd_sc_hd__'):continue
        origin=hd.cell(master)
        if destination.cell(master) is None:
            dst=destination.create_cell(master)
            dst.copy_tree(origin)
        else:
            dst=destination.cell(master)
            for index in hd.layer_indices():
                a=k.Region(origin.begin_shapes_rec(index))
                b=k.Region(dst.begin_shapes_rec(destination.layer(hd.get_info(index))))
                a.remove_properties();b.remove_properties()
                assert (a^b).is_empty(),(key,master,hd.get_info(index))
        design.insert(k.CellInstArray(dst.cell_index(),k.Trans(x,y)))
shell=k.Layout()
shell.dbu=.001
view=shell.create_cell(TOP)
view.copy_tree(top)
add_row(shell,view)
shell.write('shell_only.gds',opts)
shell._destroy()
if os.getenv('SHELL_ONLY')=='1':
    print('Shell-only test complete')
    sys.exit(0)
layout.read(str(CORE/'6_final.gds'))
# The reference uses a 1 nm DBU. GDS real8 conversion can differ by one binary64 ULP.
# Reject any actual scale mismatch. Keep integer coordinates and use the reference DBU.
import math
assert original.dbu==.001
assert abs(layout.dbu-original.dbu)<=math.ulp(original.dbu), (layout.dbu, original.dbu)
checks['core_read_dbu_um']=layout.dbu
layout.dbu=original.dbu
assert layout.dbu==.001
checks['assembly_dbu_um']=layout.dbu
_,x,y=meta['components']['mprj']
core=layout.cell('morphcore_soc')
assert core and core.bbox()==k.Box(0,0,1720000,1920000)
top.insert(k.CellInstArray(core.cell_index(),k.Trans(x,y)))
add_row(layout,top)
assert layout.top_cell().name==TOP
assert not [c.name for c in layout.each_cell() if c.is_empty()]
assert top.bbox()==k.Box(-2000,-2000,3168630,4768630)
layout.write(TOP+'.hier.gds',opts)
checks['top_cell']=top.name
checks['hier_cell_count']=layout.cells()
checks['bbox']=str(top.bbox())
checks['core_gds_sha256']=hashlib.sha256((CORE/'6_final.gds').read_bytes()).hexdigest()
checks['hier_gds_sha256']=hashlib.sha256(Path(TOP+'.hier.gds').read_bytes()).hexdigest()
Path('stream_hier.json').write_text(json.dumps(checks,indent=2)+'\n')
print(checks)
