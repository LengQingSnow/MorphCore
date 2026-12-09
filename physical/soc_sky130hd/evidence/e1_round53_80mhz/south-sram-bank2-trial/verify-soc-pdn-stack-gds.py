"""Match streamed lower and upper via instance origins to the intended SRAM stacks."""

from collections import Counter
import json
from pathlib import Path
import pya


layout = pya.Layout()
layout.read(input_gds)
top = layout.cell("morphcore_soc")
assert top is not None and layout.dbu == 0.001
plan = json.loads(Path(geometry_json).read_text())
shifts = {}
if globals().get("patch_json"):
    edits = json.loads(Path(patch_json).read_text())
    shifts = {bank["name"]: {(x, y): ny for x, y, ny in bank["via4_moves"]}
              for bank in edits["banks"]}
prefixes = {
    "via2": ("VIA_via3_4_", (69, 44)),
    "via3": ("VIA_via4_5_", (70, 44)),
    "via4": ("VIA_via5_6_", (71, 44)),
}
cell_layers = {}
for layer, (prefix, pair) in prefixes.items():
    index = layout.find_layer(*pair)
    assert index is not None
    cell_layers.update(
        (c.cell_index(), layer) for c in layout.each_cell()
        if c.name.startswith(prefix) and not c.shapes(index).is_empty()
    )
assert set(cell_layers.values()) == set(prefixes)
locations = {level: Counter() for level in prefixes}
for inst in top.each_inst():
    level = cell_layers.get(inst.cell_index)
    if level is not None:
        assert not inst.is_regular_array()
        at = inst.trans.disp
        locations[level][at.x, at.y] += 1

results = []
missing_count = 0
for bank in plan["banks"]:
    required = Counter((x, y + dy) for _, x, y, dy in bank["contacts"])
    bank_shifts = shifts.get(bank["name"], {})
    assert all(site in required for site in bank_shifts)
    upper = Counter()
    for (x,y), count in required.items():
        upper[x,bank_shifts.get((x,y),y)] += count
    missing = {layer: (upper if layer=="via4" else required) - table for layer, table in locations.items()}
    counts = {layer: len(bank["contacts"]) - sum(absent.values()) for layer, absent in missing.items()}
    missing_count += sum(sum(m.values()) for m in missing.values())
    results.append({
        "bank": bank["name"], "expected": len(bank["contacts"]), "matched": counts,
        "missing": {level: [[*position, count] for position, count in values.items()]
                    for level, values in missing.items()},
    })
Path(result_json).write_text(json.dumps(results, indent=2) + "\n")
print({layer: sum(bank["matched"][layer] for bank in results) for layer in prefixes}, flush=True)
if missing_count:
    raise RuntimeError(f"{missing_count} missing SRAM via instance anchors")
