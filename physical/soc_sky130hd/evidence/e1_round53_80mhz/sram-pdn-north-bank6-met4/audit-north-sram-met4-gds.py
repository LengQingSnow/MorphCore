"""Verify the exact metal lost by the bank-6 patch-width edits."""

import json
from pathlib import Path
import pya


def read_met4(path):
    layout = pya.Layout()
    layout.read(path)
    assert layout.dbu == 0.001
    top = layout.cell("morphcore_soc")
    assert top is not None
    m4 = layout.find_layer(71, 20)
    assert m4 is not None
    return pya.Region(top.begin_shapes_rec(m4)).merged()


base = read_met4(reference_gds)
trial = read_met4(candidate_gds)
lost = base - trial
gained = trial - base
bank_window = pya.Box(1385000, 1869080, 1676640, 1879080)
outside = lost - pya.Region(bank_window)
result = dict(removed_m4_area_um2=lost.area() / 1_000_000,
              added_m4_area_um2=gained.area() / 1_000_000,
              removed_area_outside_row_um2=outside.area() / 1_000_000,
              removed_regions=lost.count())
Path(output_json).write_text(json.dumps(result, indent=2) + "\n")
print(result, flush=True)
if lost.is_empty() or not gained.is_empty() or not outside.is_empty():
    raise RuntimeError("Unexpected M4 geometry difference")
