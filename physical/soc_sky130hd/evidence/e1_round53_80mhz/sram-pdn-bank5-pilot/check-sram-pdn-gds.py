"""Check both test supplies and each original bank-5 M2 landing in actual GDS."""

import json
from pathlib import Path

import pya


layout = pya.Layout()
layout.read(probe_gds)
top = layout.cell("sram_pdn_probe")
if top is None:
    raise RuntimeError("Unexpected GDS top")
extract = pya.LayoutToNetlist("pdn_probe", layout.dbu)
spec = {
    "met2": (69, 20), "via2": (69, 44),
    "met3": (70, 20), "via3": (70, 44),
    "met4": (71, 20), "via4": (71, 44),
    "met5": (72, 20),
}
layers = {}
for name, layer in spec.items():
    number = layout.find_layer(*layer)
    if number is None or number < 0:
        raise RuntimeError(f"Missing drawing layer {name}")
    shape = pya.Region(top.begin_shapes_rec(number)).merged()
    if shape.is_empty():
        raise RuntimeError(f"No polygons on {name}")
    extract.register(shape, name)
    extract.connect(shape)
    layers[name] = shape
chain = tuple(spec)
for a, b in zip(chain, chain[1:]):
    extract.connect(layers[a], layers[b])
extract.extract_netlist()


def cluster(layer, x_um, y_um):
    net = extract.probe_net(layers[layer], pya.DPoint(x_um,y_um))
    return None if net is None else net.cluster_id


supplies = {
    "VDD": cluster("met5",1386.0,962.88),
    "VSS": cluster("met5",1401.0,976.48),
}
if None in supplies.values() or len(set(supplies.values())) != 2:
    raise RuntimeError(f"Missing or shorted GDS supplies: {supplies}")
points=[]
reference = json.loads(Path(reference_sites).read_text())
variant_sites = json.loads(Path(active_sites).read_text())
for kind, records in (("original_location",reference), ("active_contact",variant_sites)):
    for r in records:
        x, y = (r[f"{e}_dbu"]/1000 for e in ("x","y"))
        recovered = cluster("met2", x, y)
        points.append({"scope":kind,"rail":r["net"],"x_um":x,"y_um":y,
                       "reference_cluster":supplies[r["net"]],"recovered_cluster":recovered,
                       "connected_to_correct_supply":recovered==supplies[r["net"]]})
result={"scope":"GDS metal2–metal5 connectivity with actual SRAM geometry at sampled landings",
        "distinct_power_clusters":supplies, "points":points,
        "original_locations_ok":sum(r["connected_to_correct_supply"] for r in points if r["scope"]=="original_location"),
        "original_locations":len(reference),
        "active_contacts_ok":sum(r["connected_to_correct_supply"] for r in points if r["scope"]=="active_contact"),
        "active_contacts":len(variant_sites)}
Path(audit_json).write_text(json.dumps(result,indent=2)+"\n")
for key in ("original_locations_ok","original_locations","active_contacts_ok","active_contacts"):
    print(key,result[key],flush=True)
if result["active_contacts_ok"] != len(variant_sites) or result["original_locations_ok"] != len(reference):
    raise RuntimeError("One or more intended GDS landings lack the corresponding supply")
