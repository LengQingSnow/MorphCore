"""Check the exact upper-layer marker difference in the selected north-bank VSS rows."""

from collections import Counter
import json
from pathlib import Path
import re
import sys
from xml.etree.ElementTree import parse


original, updated, output, *geometry = map(Path, sys.argv[1:])
plan = json.loads(geometry[0].read_text()) if geometry else {}
rows = plan.get("banks", [
    {"number": 6, "x_range_dbu": [1385000, 1676640]},
])
row_y = plan.get("row_y_dbu", 1874080)/1000
point = re.compile(r"(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)")


def load(path):
    report = parse(path)
    assert report.findtext("top-cell") == "morphcore_soc"
    rules = {e.findtext("name") for e in report.findall("categories/category")}
    assert {"m4.1", "m4.2", "m4.3", "m4.4a", "m5.2", "via4.2", "via4.4"} <= rules
    return Counter((e.findtext("category").strip("'"), e.findtext("cell"),
                    tuple(v.text for v in e.findall("values/value"))) for e in report.findall("items/item"))


def counts(markers):
    return dict(sorted(Counter(k[0] for k in markers.elements()).items()))


def row_for_marker(marker):
    _, cell, geometry = marker
    if cell != "morphcore_soc":
        return None
    xy = [(float(x), float(y)) for v in geometry for x, y in point.findall(v)]
    if not xy:
        return None
    x, y = (sum(axis) / len(xy) for axis in zip(*xy))
    if abs(y - row_y) > 5:
        return None
    return next((row["number"] for row in rows if row["x_range_dbu"][0] <= x * 1000 <= row["x_range_dbu"][1]), None)


old, new = map(load, (original, updated))
gone = old - new
added = new - old
result = {
    "original_upper_rules": counts(old),
    "updated_upper_rules": counts(new),
    "rows_before": {row["number"]: counts(Counter({k: n for k, n in old.items() if row_for_marker(k) == row["number"]}))
                    for row in rows},
    "rows_after": {row["number"]: counts(Counter({k: n for k, n in new.items() if row_for_marker(k) == row["number"]}))
                   for row in rows},
    "removed": counts(gone),
    "added": counts(added),
    "changes_outside_row": sum(n for c in (gone, added) for k, n in c.items() if row_for_marker(k) is None),
    "added_markers": [{"rule": rule, "cell": cell, "geometry": geo, "count": n}
                      for (rule, cell, geo), n in added.items()],
}
output.write_text(json.dumps(result, indent=2) + "\n")
print({k: v for k, v in result.items() if k != "added_markers"})
