"""Check the exact upper-layer marker difference and isolate the bank 6 VSS row."""

from collections import Counter
import json
from pathlib import Path
import re
import sys
from xml.etree.ElementTree import parse


original, updated, output = map(Path, sys.argv[1:])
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


def in_row(marker):
    _, cell, geometry = marker
    if cell != "morphcore_soc":
        return False
    xy = [(float(x), float(y)) for v in geometry for x, y in point.findall(v)]
    if not xy:
        return False
    x, y = (sum(axis) / len(xy) for axis in zip(*xy))
    return 1385 <= x <= 1676.64 and abs(y - 1874.080) <= 5


old, new = map(load, (original, updated))
gone = old - new
added = new - old
result = {
    "original_upper_rules": counts(old),
    "updated_upper_rules": counts(new),
    "bank6_vss_row_before": counts(Counter({k: n for k, n in old.items() if in_row(k)})),
    "bank6_vss_row_after": counts(Counter({k: n for k, n in new.items() if in_row(k)})),
    "removed": counts(gone),
    "added": counts(added),
    "changes_outside_row": sum(n for c in (gone, added) for k, n in c.items() if not in_row(k)),
    "added_markers": [{"rule": rule, "cell": cell, "geometry": geo, "count": n}
                      for (rule, cell, geo), n in added.items()],
}
output.write_text(json.dumps(result, indent=2) + "\n")
print({k: v for k, v in result.items() if k != "added_markers"})
