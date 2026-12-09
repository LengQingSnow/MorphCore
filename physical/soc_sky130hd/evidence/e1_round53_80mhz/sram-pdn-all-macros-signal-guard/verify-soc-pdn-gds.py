"""Verify each streamed contact's via4-layer instance anchor."""

from collections import Counter
import json
from pathlib import Path
import pya


layout = pya.Layout()
layout.read(input_gds)
top = layout.cell("morphcore_soc")
assert top is not None and layout.dbu == 0.001
geometry = json.loads(Path(geometry_json).read_text())
layer = layout.find_layer(71, 44)
assert layer is not None
cells_with_cut = {
    c.cell_index() for c in layout.each_cell()
    if c.name.startswith("VIA_via5_6_") and not c.shapes(layer).is_empty()
}
assert cells_with_cut
anchors = Counter(
    (inst.trans.disp.x, inst.trans.disp.y) for inst in top.each_inst()
    if inst.cell_index in cells_with_cut
)
result = []
bad = 0
for bank in geometry["banks"]:
    expected = Counter((x, y + dy) for _, x, y, dy in bank["contacts"])
    assert all(count == 1 for count in expected.values())
    bbox = pya.Box(*bank["bbox_dbu"])
    actual = Counter()
    for (x, y), count in anchors.items():
        if bbox.contains(pya.Point(x, y)):
            actual[x, y] += count
    missing = expected - actual
    extra = actual - expected
    result.append({"bank": bank["name"], "planned": len(expected),
                   "verified": sum((expected & actual).values()),
                   "additional_via_anchors_not_in_pdn_plan": sum(extra.values()),
                   "missing": [[*point, n] for point, n in missing.items()]})
    bad += sum(missing.values())
Path(result_json).write_text(json.dumps(result, indent=2) + "\n")
print([dict(bank=r["bank"], verified=r["verified"], planned=r["planned"], extra=r["additional_via_anchors_not_in_pdn_plan"])
       for r in result], flush=True)
if bad:
    raise RuntimeError(f"{bad} missing via4 cuts")
