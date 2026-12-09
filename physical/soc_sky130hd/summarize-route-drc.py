"""Summarize a single TritonRoute DRC report without modifying its markers."""
import argparse
import collections
import json
import re
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("report", type=Path)
args = parser.parse_args()
records = args.report.read_text(encoding="utf-8", errors="replace").split("violation type: ")[1:]
kinds, layers, regions, nets, short_kinds = (collections.Counter() for _ in range(5))
for record in records:
    lines = record.splitlines()
    kind = lines[0].strip()
    sources = re.findall(r"net:(\S+)", record)
    loc = re.search(r"bbox = \(([-\d.]+), ([-\d.]+)\) - \(([-\d.]+), ([-\d.]+)\) on Layer (\S+)", record)
    if not loc:
        raise ValueError(f"Cannot parse marker geometry: {lines!r}")
    x0, y0, x1, y1 = (float(n) for n in loc.groups()[:4])
    grid_x, grid_y = int((x0 + x1) / 200) * 100, int((y0 + y1) / 200) * 100
    kinds[kind] += 1
    layers[loc[5]] += 1
    regions[f"{grid_x},{grid_y}"] += 1
    nets.update(set(sources))
    if kind == "Short":
        if set(sources).intersection(("VDD", "VSS")):
            label = "contains VDD or VSS"
        elif len(set(sources)) >= 2:
            label = "two or more named signal nets"
        else:
            label = "other sources"
        short_kinds[label] += 1
print(json.dumps({
    "source": args.report.name, "markers": len(records),
    "by_rule": dict(kinds.most_common()), "by_layer": dict(layers.most_common()),
    "short_sources": dict(short_kinds.most_common()),
    "top_100um_squares_lower_left": dict(regions.most_common(12)),
    "top_named_nets": dict(nets.most_common(20))
}, indent=2))
