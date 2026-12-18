"""Flatten only the SRAM22 master internally, before any technology reader interprets contacts.

This follows the project's sram_lvs/mask_flat.py, check_masks.py, check_embedded.py
and soc_lvs_flat_macro.py method. Neither the thirteen references nor other masters
are flattened. Re-read the serialized deliverable to compare all masks and labels.
"""
import pya as k
import json, hashlib,sys,gc
from collections import Counter
from pathlib import Path
sys.stdout.reconfigure(line_buffering=True)
TOP='openframe_project_wrapper'
MAC='sram22_256x32m4w8'
def digest(path):
    h=hashlib.sha256()
    with Path(path).open('rb') as f:
        for b in iter(lambda:f.read(2**20),b''):h.update(b)
    return h.hexdigest()
def read(path):
    l=k.Layout()
    l.read(str(path))
    assert l.dbu==.001
    return l
def opts(c):
    o=k.SaveLayoutOptions()
    o.gds2_write_timestamps=False
    o.select_cell(c.cell_index())
    return o
def positions(layout):
    insts=[q for q in layout.cell('morphcore_soc').each_inst() if q.cell.name==MAC]
    assert all(not q.is_regular_array() for q in insts)
    pos=sorted(str(q.cplx_trans) for q in insts)
    assert len(pos)==len(set(pos))==13
    return pos
meta=json.loads(Path('stream_hier.json').read_text())
original=TOP+'.hier.gds'
final=TOP+'.gds'
assert digest(original)==meta['hier_gds_sha256']
layout=read(original)
top=layout.top_cell()
assert top.name==TOP
macro=layout.cell(MAC)
before=macro.bbox()
locs=positions(layout)
print('SRAM22 master',macro.name,'bbox',before,'at',len(locs),'instances')
reference='sram22_source.gds'
layout.write(reference,opts(macro))
# Copy all polygon types with transforms. Preserve the SRAM master's own labels,
# no descendant labels are promoted to physical ports.
flat=k.Layout()
flat.dbu=layout.dbu
dest=flat.create_cell(MAC)
for idx in layout.layer_indices():
    target=dest.shapes(flat.layer(layout.get_info(idx)))
    target.insert(k.Region(macro.begin_shapes_rec(idx)))
    for s in macro.shapes(idx).each():
        if s.is_text():target.insert(s.text)
macro.clear()
macro.copy_tree(dest)
assert macro.bbox()==before and not list(macro.each_inst())
assert positions(layout)==locs
layout.write(final,opts(top))
print('Serialized full wrapper with normalized SRAM master.')
del dest,top,macro,target
flat._destroy()
layout._destroy()
gc.collect()
out=read(final)
ref=read(reference)
orig=ref.top_cell()
result=out.cell(MAC)
assert out.top_cell().name==TOP
assert orig.name==result.name==MAC and not list(result.each_inst())
assert positions(out)==locs and orig.bbox()==result.bbox()==before
def layers(l):
    return {(l.get_info(i).layer,l.get_info(i).datatype):i for i in l.layer_indices()}
a,b=layers(ref),layers(out)
def shapes(cell,idx):
    r=k.Region(cell.begin_shapes_rec(idx)) if idx is not None else k.Region()
    r.remove_properties()
    texts=Counter(str(s.text) for s in cell.shapes(idx).each() if s.is_text()) if idx is not None else Counter()
    return r,texts
details=[]
for pair in sorted(set(a)|set(b)):
    ra,ta=shapes(orig,a.get(pair))
    rb,tb=shapes(result,b.get(pair))
    if ra.is_empty() and rb.is_empty() and not (ta or tb):continue
    x=ra^rb
    details.append({'layer':pair,'reference_text':sum(ta.values()),'actual_text':sum(tb.values()),
                    'missing_text':sum((ta-tb).values()),'extra_text':sum((tb-ta).values()),
                    'xor_area_nm2':x.area(),'xor_polygons':x.size()})
    print(pair,'XOR',x.area(),'labels',sum(tb.values()))
report={'master':MAC,'instances':len(locs),'locations':locs,'reference_sha256':digest(reference),
        'original_wrapper_sha256':digest(original),'normalized_wrapper_sha256':digest(final),
        'mask_pairs':len(details),'top_labels':sum(row['actual_text'] for row in details),
        'mask_xor_nm2':sum(row['xor_area_nm2'] for row in details),'layers':details}
Path('sram22_xor.json').write_text(json.dumps(report,indent=2)+'\n')
assert report['top_labels']==1480 and report['mask_pairs']==40, (report['top_labels'],report['mask_pairs'])
assert all(not (r['missing_text'] or r['extra_text'] or r['xor_area_nm2'] or r['xor_polygons']) for r in details)
meta.update({'cell_count':out.cells(),'wrapper_gds_sha256':report['normalized_wrapper_sha256']})
Path('stream.json').write_text(json.dumps(meta,indent=2)+'\n')
print('PASS: 13 placed SRAM22 master references, 40 mask pairs, 1480 external labels, 0 XOR')
