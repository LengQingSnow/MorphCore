"""Extract both macro supply clusters from the actual full-bank pilot GDS."""

import json
from pathlib import Path

import pya


layout = pya.Layout()
layout.read(probe_gds)
top = layout.cell("sram_bank5_pdn")
if top is None:
    raise ValueError("Incorrect GDS top")
extract = pya.LayoutToNetlist("full_bank5_pdn", layout.dbu)
pairs = [(69,20), (69,44), (70,20), (70,44), (71,20), (71,44), (72,20)]
regions = []
for pair in pairs:
    index = layout.find_layer(*pair)
    if index is None or index < 0:
        raise ValueError(f"Missing layer {pair}")
    layer = pya.Region(top.begin_shapes_rec(index)).merged()
    if layer.is_empty():
        raise ValueError(f"Empty layer {pair}")
    extract.register(layer,str(pair))
    extract.connect(layer)
    regions.append(layer)
for a,b in zip(regions,regions[1:]):
    extract.connect(a,b)
extract.extract_netlist()


def cluster(region, x, y):
    net = extract.probe_net(region,pya.DPoint(x/1000,y/1000))
    return None if net is None else net.cluster_id


reference = json.loads(Path(original_geometry).read_text())
candidate = json.loads(Path(active_geometry).read_text())
supplies={rail:cluster(regions[-1],*xy) for rail,xy in candidate["source_xy_dbu"].items()}
if None in supplies.values() or len(set(supplies.values())) != 2:
    raise RuntimeError(f"Missing or interconnected rails: {supplies}")

failures=[]
result={"source_gds":probe_gds,"clusters":supplies}
for kind, contacts in (("original",reference["contacts"]),("active",candidate["contacts"])):
    okay=0
    for site in contacts:
        recovered=cluster(regions[0],site["x_dbu"],site["y_dbu"])
        if recovered != supplies[site["net"]]:
            failures.append({"sample":kind,"site":site,"cluster":recovered})
        else:
            okay+=1
    result[kind]={"total":len(contacts),"matched":okay}
result["failures"]=failures
Path(out_json).write_text(json.dumps(result,indent=2)+"\n")
print({key: val for key,val in result.items() if key!="failures"},flush=True)
if failures:
    raise RuntimeError(f"{len(failures)} GDS connection mismatches")
