"""Screen potential net59 met5 jumper locations against round-48 GDS geometry."""

from collections import Counter
import json

import pya


def geometry(top, layout, layer, window):
    index = layout.find_layer(*layer)
    if index is None:
        raise RuntimeError(f"Missing GDS layer {layer}")
    return pya.Region(top.begin_shapes_rec_overlapping(index, window)) & pya.Region(window)


layout = pya.Layout()
layout.read(input_gds)
top = layout.cell("morphcore_soc")
if top is None or abs(layout.dbu - 0.001) > 1e-9:
    raise RuntimeError("Expected the MorphCore top cell and 1 nm database units")

window = pya.Box(1353000, 920000, 1681000, 932000)
upper = geometry(top, layout, (72, 20), window)
met4 = geometry(top, layout, (71, 20), window)
cuts = geometry(top, layout, (71, 44), window)
met3 = geometry(top, layout, (70, 20), window)
lower_cuts = geometry(top, layout, (70, 44), window)

# Both landing points use the met4 preferred-direction tracks. These bounds
# are a conservative rectangular clearance screen for a short jumper.
lower_y = 925820
upper_tracks = (923100, 926500, lower_y)
findings = []
rejections = Counter()


def occupied(layer, bounds):
    return not layer.interacting(pya.Region(pya.Box(*bounds))).is_empty()


for x1 in range(1641740, 1676350, 920):
    for span in (3680, 5520, 7360):
        x2 = x1 + span
        if x2 > 1676810:
            continue
        for upper_y in upper_tracks:
            upper_clear = not occupied(upper, (x1 - 2400, upper_y - 2400, x2 + 2400, upper_y + 2400))
            met4_clear = not any(occupied(met4, (x - 900, min(lower_y, upper_y) - 900,
                                                   x + 900, max(lower_y, upper_y) + 900))
                                 for x in (x1, x2))
            cuts_clear = not any(occupied(layer, (x - keepout, y - keepout, x + keepout, y + keepout))
                                 for layer, y, keepout in ((cuts, upper_y, 1200), (lower_cuts, lower_y, 530))
                                 for x in (x1, x2))
            # The original met3 track is expected here. Check only its neighbors.
            lower_clear = not any(occupied(met3, (x - 500, lower_y + a, x + 500, lower_y + b))
                                  for x in (x1, x2) for a, b in ((-620, -180), (180, 620)))
            blocked = [name for name, clear in (("met5", upper_clear), ("met4", met4_clear),
                                                ("cuts", cuts_clear), ("met3", lower_clear)) if not clear]
            if blocked:
                rejections.update(blocked)
                continue
            findings.append({"x1_dbu": x1, "x2_dbu": x2, "lower_y_dbu": lower_y, "upper_y_dbu": upper_y})

print(json.dumps({"net": "net59", "complete": True, "clearance_candidates": findings,
                  "blocked_by": dict(rejections)}))
