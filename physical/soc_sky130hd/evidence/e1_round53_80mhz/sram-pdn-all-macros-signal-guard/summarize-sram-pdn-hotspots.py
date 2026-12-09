"""Group actual upper-metal DRC markers by SRAM bank and nearest original stripe."""

from collections import Counter, defaultdict
import json
from pathlib import Path
import re
import sys
from xml.etree.ElementTree import parse


report, geometry, output = map(Path, sys.argv[1:])
root = parse(report)
assert root.findtext("top-cell") == "morphcore_soc"
banks = json.loads(geometry.read_text())["banks"]
points = re.compile(r"(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)")
by_bank = defaultdict(Counter)
rows = defaultdict(Counter)
other = Counter()
for marker in root.findall("items/item"):
    rule = marker.findtext("category").strip("'")
    if rule not in {"m4.2", "via4.2"}:
        continue
    if marker.findtext("cell") != "morphcore_soc":
        other[rule] += 1
        continue
    coords = [(float(x) * 1000, float(y) * 1000)
              for value in marker.findall("values/value") for x, y in points.findall(value.text)]
    assert coords
    x, y = (sum(axis) / len(coords) for axis in zip(*coords))
    for bank in banks:
        l, b, r, t = bank["bbox_dbu"]
        if l - 5000 <= x <= r + 5000 and b - 5000 <= y <= t + 5000:
            name = bank["name"]
            by_bank[name][rule] += 1
            candidates = bank["overlays"]
            row = min(candidates, key=lambda s: abs(y - s["source_y_dbu"]))
            if abs(y - row["source_y_dbu"]) <= 5000:
                rows[name, row["net"], row["source_y_dbu"]][rule] += 1
            break
    else:
        other[rule] += 1

ranked = sorted(rows.items(), key=lambda pair: sum(pair[1].values()), reverse=True)
result = {
    "rule_counts_by_bank": by_bank,
    "other_or_non_top_level": other,
    "near_stripe": [dict(bank=bank, net=net, source_y_um=y/1000, counts=count)
                    for (bank, net, y), count in ranked],
}
output.write_text(json.dumps(result, indent=2) + "\n")
print(f"{sum(sum(c.values()) for c in by_bank.values())} upper-metal markers in/near SRAMs; outside: {dict(other)}")
print(json.dumps(result["near_stripe"][:12]))
