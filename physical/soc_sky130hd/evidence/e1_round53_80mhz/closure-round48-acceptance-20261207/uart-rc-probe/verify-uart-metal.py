"""Compare the UART TX mask geometry before and after joining DEF segments."""

import json

import pya


roi = pya.Box(887030, -1000, 889030, 12390)


def mask(gds):
    layout = pya.Layout()
    layout.read(gds)
    assert abs(layout.dbu - 0.001) < 1e-9
    top = layout.cell("morphcore_soc")
    layer = layout.find_layer(69, 20)
    assert top is not None and layer is not None
    metal = pya.Region(top.begin_shapes_rec_overlapping(layer, roi)) & pya.Region(roi)
    assert not metal.is_empty()
    return metal.merged()


changed = mask(before_gds) ^ mask(after_gds)
assert changed.is_empty(), f"The UART TX met2 mask changed: {changed.area()} nm²"
print(json.dumps({"scope": "UART TX met2", "roi_nm": [roi.left, roi.bottom, roi.right, roi.top],
                  "changed_area_nm2": changed.area()}))
