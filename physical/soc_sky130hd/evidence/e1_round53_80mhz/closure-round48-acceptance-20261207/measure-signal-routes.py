"""Summarize length and SPEF RC for the three examined signal nets."""

from collections import Counter
import json
from pathlib import Path
import re
import sys


path = Path(sys.argv[1])
targets = {"net31", "net59", "net64"}
metrics = {name: {"length_um": Counter(), "wire_resistors": 0, "resistance_sum_ohms": 0.0}
           for name in sorted(targets)}

with (path / "6_final.def").open() as stream:
    for line in stream:
        if line.startswith("NETS "):
            break
    active = None
    current_layer = None
    last = None
    consumed = set()
    for line in stream:
        if line.startswith("END NETS"):
            break
        line = line.strip()
        if line.startswith("- "):
            net = line.split()[1]
            active = metrics.get(net)
            if active is not None:
                consumed.add(net)
        if active is None:
            if consumed == targets:
                break
            continue
        if match := re.match(r"(?:\+ ROUTED|NEW) (\w+)", line):
            current_layer = match[1]
            last = None
        if not current_layer or not line.startswith(("+ ROUTED", "NEW")):
            continue
        for a, b in re.findall(r"\(\s+(-?\d+|\*)\s+(-?\d+|\*)[^)]*\)", line):
            xx, yy = (int(a) if a != "*" else last[0], int(b) if b != "*" else last[1])
            if last is not None:
                active["length_um"][current_layer] += (abs(xx - last[0]) + abs(yy - last[1])) / 1000
            last = (xx, yy)
        if line.endswith(";"):
            current_layer = None
    assert consumed == targets

codes = {}
with (path / "6_final.spef").open() as stream:
    active = None
    section = None
    for line in stream:
        fields = line.split()
        if not fields:
            continue
        if not active and len(fields) == 2 and fields[0][1:].isdigit() and fields[1] in targets:
            codes[fields[0]] = fields[1]
        if fields[0] == "*D_NET":
            active = metrics.get(codes.get(fields[1]))
            section = None
            if active is not None:
                active["spef_total_cap_pf"] = float(fields[2])
        elif active is not None and fields[0] == "*RES":
            section = "resistance"
        elif active is not None and fields[0] == "*END":
            active = None
            if all("spef_total_cap_pf" in entry for entry in metrics.values()):
                break
        elif active is not None and section == "resistance" and fields[0].isdigit():
            active["wire_resistors"] += 1
            active["resistance_sum_ohms"] += float(fields[-1])

for name, entry in metrics.items():
    assert "spef_total_cap_pf" in entry and entry["wire_resistors"], name
    entry["total_length_um"] = round(sum(entry["length_um"].values()), 3)
    entry["length_um"] = {layer: round(length, 3) for layer, length in entry["length_um"].items()}
    entry["resistance_sum_ohms"] = round(entry["resistance_sum_ohms"], 3)
print(json.dumps(metrics, indent=2))
