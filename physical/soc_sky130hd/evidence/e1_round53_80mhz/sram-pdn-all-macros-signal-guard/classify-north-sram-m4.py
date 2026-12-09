"""Relate measured M4 spacing edges to pad types for the repeated north SRAM row."""

from collections import Counter, defaultdict
import json
from pathlib import Path
import re
import runpy
import sys
from xml.etree.ElementTree import parse


source, lef, plan_path, markers, output = map(Path, sys.argv[1:])
builder = runpy.run_path(str(Path(__file__).with_name("expand-sram-pdn.py")))
w, h, _ = builder["lef_ports"](lef)
bboxes, vias, _, all_stacks, all_fill, _ = builder["load_def"](source, w, h)
plan = json.loads(plan_path.read_text())
edge = re.compile(r"\((.*?)\)")
point = re.compile(r"(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)")
coord = builder["COORD"]
target = 1874080
macro_names = {b["name"] for b in plan["banks"] if any(s["source_y_dbu"] == target for s in b["overlays"])}
by_bank = defaultdict(list)
for bank in plan["banks"]:
    name = bank["name"]
    if name not in macro_names:
        continue
    for rail, x, y, dy in bank["contacts"]:
        if rail != "VSS" or abs(y - target) > 100:
            continue
        key = (rail, x, y)
        stack = all_stacks[name][key]
        by_bank[name].extend(
            (tag, builder["translate"](vias[stack[metal][1].split()[-1]][i], x, y + dy))
            for tag, metal, i in (("via4_lower_enclosure", "met4", 1), ("via3_upper_enclosure", "met3", 2))
        )
        for _, pad in all_fill[name].get(key, ()):
            if pad.startswith("met4 "):
                (a,b),(c,d) = [tuple(map(int, vals)) for vals in coord.findall(pad)]
                half = int(pad.split()[1]) // 2
                by_bank[name].append(("met4_drcfill", (min(a,c)-half, min(b,d)-half+dy,
                                                      max(a,c)+half, max(b,d)+half+dy)))


totals = Counter()
by_class = Counter()
for marker in parse(markers).findall("items/item"):
    if marker.findtext("category").strip("'") != "m4.2" or marker.findtext("cell") != "morphcore_soc":
        continue
    for value in marker.findall("values/value"):
        edges = [[(float(x) * 1000, float(y) * 1000) for x,y in point.findall(s)] for s in edge.findall(value.text)]
        assert len(edges) == 2, value.text
        x, y = (sum(a) / len(a) for a in zip(*(p for pts in edges for p in pts)))
        if abs(y - target) > 5000:
            continue
        name = next((n for n in macro_names if bboxes[n][0] <= x <= bboxes[n][2]), None)
        if name is None:
            continue
        totals[name] += 1
        tags = []
        for coords in edges:
            u, v = (sum(a) / len(a) for a in zip(*coords))
            found = {tag for tag,(l,b,r,t) in by_bank[name]
                     if l-1 <= u <= r+1 and b-1 <= v <= t+1}
            tags.append("+".join(sorted(found)) or "other_m4")
        by_class[" / ".join(sorted(tags))] += 1
report = {"spacing_marks_by_macro": totals, "edge_pair_shape_categories": by_class}
output.write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
