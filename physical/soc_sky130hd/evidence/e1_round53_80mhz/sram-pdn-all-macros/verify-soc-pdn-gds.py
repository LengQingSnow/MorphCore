"""Verify exact top-level via4 cut locations for each SRAM in streamed GDS."""

from collections import Counter
import json
from pathlib import Path
import pya


layout = pya.Layout()
layout.read(input_gds)
top = layout.cell("morphcore_soc")
assert top is not None and layout.dbu == 0.001
layer = layout.find_layer(71, 44)
assert layer is not None
geometry = json.loads(Path(geometry_json).read_text())
result = []
bad = 0
for bank in geometry["banks"]:
    expected = Counter((x, y + dy) for _, x, y, dy in bank["contacts"])
    assert all(count == 1 for count in expected.values())
    bbox = pya.Box(*bank["bbox_dbu"])
    actual = Counter()
    for s in top.shapes(layer).each_overlapping(bbox):
        center = s.bbox().center()
        if bbox.contains(center):
            actual[center.x, center.y] += 1
    missing = expected - actual
    extra = actual - expected
    result.append({"bank": bank["name"], "planned": len(expected),
                   "verified": sum((expected & actual).values()),
                   "additional_cuts_not_in_pdn_plan": sum(extra.values()),
                   "missing": [[*point, n] for point, n in missing.items()]})
    bad += sum(missing.values())
Path(result_json).write_text(json.dumps(result, indent=2) + "\n")
print([dict(bank=r["bank"], verified=r["verified"], planned=r["planned"], extra=r["additional_cuts_not_in_pdn_plan"])
       for r in result], flush=True)
if bad:
    raise RuntimeError(f"{bad} missing via4 cuts")
