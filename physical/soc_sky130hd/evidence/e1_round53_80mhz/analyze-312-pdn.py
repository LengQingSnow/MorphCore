from collections import Counter, defaultdict
from pathlib import Path
import json
import re
import sys
from xml.etree.ElementTree import parse


source_def, marker_file = map(Path, sys.argv[1:3])
strides = 4000
shape_index = defaultdict(list)
initial_shapes = Counter()
net = None


def bins(box, expand=0):
    x0, y0, x1, y1 = box
    for x in range((x0 - expand) // strides, (x1 + expand) // strides + 1):
        for y in range((y0 - expand) // strides, (y1 + expand) // strides + 1):
            yield x, y


def add(kind, box):
    item = (box, net, kind)
    initial_shapes[kind] += 1
    for key in bins(box):
        shape_index[key].append(item)


with source_def.open() as source:
    active = False
    for raw in source:
        if raw.startswith("SPECIALNETS "):
            active = True
            continue
        if raw.startswith("END SPECIALNETS"):
            break
        if not active:
            continue
        line = raw.strip()
        if line.startswith("- "):
            net = line.split()[1]
        if net not in {"VDD", "VSS"}:
            continue
        if m := re.fullmatch(r"(?:\+ ROUTED|NEW) met4 (\d+) \+ SHAPE (\w+) \( (-?\d+) (-?\d+) \) \( (-?\d+|\*) (-?\d+|\*) \)", line):
            width, kind, x0, y0, x1, y1 = m.groups()
            x0, y0 = int(x0), int(y0)
            x1, y1 = (x0 if x1 == "*" else int(x1)), (y0 if y1 == "*" else int(y1))
            half = int(width) // 2
            add(kind, (min(x0,x1) - half, min(y0,y1) - half, max(x0,x1) + half, max(y0,y1) + half))
        elif m := re.fullmatch(r"(?:\+ ROUTED|NEW) met4 0 \+ SHAPE \w+ \( (-?\d+) (-?\d+) \) (via5_6_\S+)", line):
            x, y = map(int, m.groups()[:2])
            add("via4_pdn_center", (x, y, x, y))


def distance_dbu(a, b):
    return max(0, a[0]-b[2], b[0]-a[2], a[1]-b[3], b[1]-a[3])


aggregate = defaultdict(Counter)
examples = defaultdict(list)
for marker in parse(marker_file).findall("items/item"):
    rule = marker.findtext("category").strip("'")
    if rule not in {"m4.2", "via4.2", "m3.6"}:
        continue
    points = [(round(float(x) * 1000), round(float(y) * 1000))
              for x, y in re.findall(r"(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)", marker.findtext("values/value", ""))]
    xs, ys = zip(*points)
    box = (min(xs), min(ys), max(xs), max(ys))
    candidates = {item for key in bins(box, 2000) for item in shape_index[key]}
    distances = {}
    for shape, rail, kind in candidates:
        distances[kind] = min(distances.get(kind, 999999), distance_dbu(shape, box))
    counter = aggregate[rule]
    counter["all"] += 1
    if distances.get("DRCFILL", 999999) <= 300:
        counter["within_0.30um_of_pdn_met4_drcfill"] += 1
    if distances.get("via4_pdn_center", 999999) <= 1200:
        counter["within_1.20um_of_pdn_via4_center"] += 1
    if len(examples[rule]) < 3:
        examples[rule].append({"box_um": [c/1000 for c in box],
                               "nearest_pdn_parts_um": {k:v/1000 for k,v in distances.items()}})
print(json.dumps({"scope":"DEF VDD/VSS special routes, bbox distances; proximity is not proof of source pair.",
                  "indexed_shapes":dict(initial_shapes),
                  "rules":{k:dict(v) for k,v in aggregate.items()},
                  "examples":dict(examples)},indent=2))
