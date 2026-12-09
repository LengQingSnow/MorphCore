"""Confirm which drawn layers changed when only SRAM upper vias were moved."""

import json
from pathlib import Path
import pya


def layout_top(path):
    layout = pya.Layout()
    layout.read(path)
    assert layout.dbu == 0.001
    top = layout.cell("morphcore_soc")
    assert top is not None
    return layout, top


def layer_region(layout, top, pair):
    layer = layout.find_layer(*pair)
    assert layer is not None
    return pya.Region(top.begin_shapes_rec(layer)).merged()


reference, reference_top = layout_top(reference_gds)
candidate, candidate_top = layout_top(candidate_gds)
plan = json.loads(Path(patch_json).read_text())
windows = pya.Region()
for bank in plan["banks"]:
    x0,x1=bank["x_range_dbu"]
    y=plan["row_y_dbu"]
    windows.insert(pya.Box(x0,y-5000,x1,y+5000))

results={}
for layer,pair in {"met4":(71,20),"via4":(71,44),"met5":(72,20)}.items():
    before=layer_region(reference, reference_top,pair)
    after=layer_region(candidate,candidate_top,pair)
    difference=before ^ after
    results[layer]={"changed_area_um2":difference.area()/1e6,"outside_scope_um2":(difference-windows).area()/1e6}
assert results["met5"]["changed_area_um2"]==0
assert all(layer["outside_scope_um2"]==0 for layer in results.values())
Path(output_json).write_text(json.dumps(results,indent=2)+"\n")
print(results,flush=True)
