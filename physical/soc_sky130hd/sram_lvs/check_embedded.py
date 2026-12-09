"""Confirm every SRAM occurrence in routed GDS is a transform of the reviewed master."""
from collections import Counter
import json
from pathlib import Path
import pya

def load_gds(path):
    layout = pya.Layout()
    layout.read(path)
    return layout

def layer_map(layout):
    return {(layout.get_info(i).layer, layout.get_info(i).datatype): i
            for i in layout.layer_indices()}

def masks(cell, idx):
    return pya.Region(cell.begin_shapes_rec(idx)) if idx is not None else pya.Region()

def labels(cell, idx):
    return Counter(str(s.text) for s in cell.shapes(idx).each() if s.is_text()) if idx is not None else Counter()

ref = load_gds(macro_gds)
layout = load_gds(chip_gds)
assert layout.dbu == ref.dbu
expected = ref.top_cell()
actual = layout.cell(expected.name)
top = layout.cell(top_name)
assert actual and top and actual.bbox() == expected.bbox()
raw_refs = [inst for inst in top.each_inst() if inst.cell_index == actual.cell_index()]
assert all(not inst.is_regular_array() for inst in raw_refs)
refs = sorted(str(inst.cplx_trans) for inst in raw_refs)
assert len(set(refs)) == len(refs) == int(count)
rr = layer_map(ref)
lr = layer_map(layout)
delta = []
for key in sorted(rr.keys() | lr.keys()):
    a, b = masks(expected, rr.get(key)), masks(actual, lr.get(key))
    x = a ^ b
    ta, tb = labels(expected, rr.get(key)), labels(actual, lr.get(key))
    if not a.is_empty() or not b.is_empty() or ta or tb:
        delta.append(dict(layer=list(key), xor_area_dbu2=x.area(),
                          reference_text=sum(ta.values()), actual_text=sum(tb.values()),
                          missing_text=sum((ta-tb).values()), extra_text=sum((tb-ta).values())))
errors = [v for v in delta if v["xor_area_dbu2"] or v["missing_text"] or v["extra_text"]]
result = dict(top=top.name, master=expected.name, instance_count=len(refs), transforms=refs,
              mask_dbu_um=ref.dbu, nonempty_mask_or_label_pairs=len(delta),
              reference_labels=sum(v["reference_text"] for v in delta), layers=delta, errors=errors)
Path(output).write_text(json.dumps(result,indent=2)+"\n")
assert not errors, errors
print(f"{top.name}: {len(refs)} SRAM copies verified; zero polygon XOR on {len(delta)} nonempty layer pairs; all {result['reference_labels']} master labels match.")

