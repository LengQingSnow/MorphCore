"""KLayout batch macro (-rd gds=... -rd rdb=...); report marker centres in cell-local 81/2."""
from collections import Counter
import json
import re
import xml.etree.ElementTree as ET
import pya

layout = pya.Layout()
layout.read(gds)
top = layout.top_cell()
index = layout.find_layer(81, 2)
if index is None or index < 0:
    raise RuntimeError("No areaid.ce (81/2) layer defined")
marker_cells = {c.name: c.shapes(index).size() for c in layout.each_cell()
                if not c.shapes(index).is_empty()}
rows = Counter()
memory_by_cell = {}
for item in ET.parse(rdb).findall("items/item"):
    cell_name = item.findtext("cell")
    rule = item.findtext("category").strip("'")
    if cell_name not in memory_by_cell:
        cell = layout.cell(cell_name)
        if cell is None:
            raise RuntimeError("Missing GDS cell " + cell_name)
        merged = pya.Region(cell.begin_shapes_rec(index)).merged()
        memory_by_cell[cell_name] = list(merged.each())
    value = item.findtext("values/value")
    points = re.findall(r"(-?[0-9.]+),(-?[0-9.]+)", value)
    if not points:
        raise RuntimeError("Unrecognized marker geometry " + value)
    x, y = zip(*((float(x), float(y)) for x, y in points))
    center = pya.Point(round((max(x)+min(x))/(2*layout.dbu)),
                       round((max(y)+min(y))/(2*layout.dbu)))
    inside = any(poly.bbox().contains(center) and poly.inside(center)
                 for poly in memory_by_cell[cell_name])
    rows[(rule, cell_name, inside)] += 1
print(json.dumps({"top":top.name,"dbu_um":layout.dbu,
  "marker_layer":"areaid.ce (81,2)","direct_marker_shapes_by_cell":marker_cells,
  "spelling_exception_s8rf2_xcmvpp_hd5_cells":
    [c.name for c in layout.each_cell() if c.name.startswith("s8rf2_xcmvpp_hd5_")],
  "interpretation":"centre relative to descendant markers in each RDB cell; ancestor context excluded",
  "rule_cell_local_centres":[{"rule":r,"cell":c,"inside":i,"items":n}
                           for (r,c,i),n in sorted(rows.items())]},indent=2))
