"""Export actual top-level signal metal and via boxes near SRAMs from baseline GDS."""

from collections import Counter
import json
from pathlib import Path
import pya

LAYERS = {
    "met2": (69, 20), "met3": (70, 20), "met4": (71, 20), "met5": (72, 20),
    "via2": (69, 44), "via3": (70, 44), "via4": (71, 44),
}
plan = json.loads(Path(geometry_json).read_text())
layout = pya.Layout()
layout.read(input_gds)
assert layout.dbu == 0.001
top = layout.cell("morphcore_soc")
assert top is not None
boxes = {}
for bank in plan["banks"]:
    xmin, ymin, xmax, ymax = bank["bbox_dbu"]
    boxes[bank["name"]] = pya.Box(xmin - 8000, ymin - 8000, xmax + 8000, ymax + 8000)
layers = {name: layout.find_layer(*pair) for name, pair in LAYERS.items()}
result = {bank: {layer: set() for layer in layers} for bank in boxes}


def record(bank, layer, bounds):
    result[bank][layer].add((bounds.left, bounds.bottom, bounds.right, bounds.top))


for bank, bounds in boxes.items():
    for name in ("met2", "met3", "met4", "met5"):
        for shape in top.shapes(layers[name]).each_overlapping(bounds):
            net = shape.property(1)
            if net in (None, "VDD", "VSS"):
                continue
            record(bank, name, shape.bbox())


via_shapes = {}
for inst in top.each_inst():
    cell = inst.cell
    if not cell.name.startswith("VIA_M"):
        continue
    if cell.cell_index() not in via_shapes:
        via_shapes[cell.cell_index()] = [
            (name, shape.bbox()) for name, layer in layers.items()
            for shape in cell.shapes(layer).each()
        ]
    shape = via_shapes[cell.cell_index()]
    if not shape:
        continue
    assert not inst.is_regular_array()
    inst_box = inst.bbox()
    for bank, bounds in boxes.items():
        if inst_box.overlaps(bounds):
            for layer, box in shape:
                record(bank, layer, box.transformed(inst.trans))


summary = Counter()
for shapes in result.values():
    summary.update({level: len(bounds) for level, bounds in shapes.items()})
output = {bank: {layer: sorted(shapes) for layer, shapes in levels.items()} for bank, levels in result.items()}
Path(result_json).write_text(json.dumps(output, separators=(",", ":")) + "\n")
print(dict(summary), flush=True)
