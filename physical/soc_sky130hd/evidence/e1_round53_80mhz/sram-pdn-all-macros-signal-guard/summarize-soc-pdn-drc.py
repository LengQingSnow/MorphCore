"""Compare whole-chip BEOL markers and identify which SRAM footprints they touch."""

from collections import Counter
import json
from pathlib import Path
import re
import sys
from xml.etree.ElementTree import parse


baseline, candidate, geometry, output = map(Path, sys.argv[1:])
banks = json.loads(geometry.read_text())["banks"]
coordinate = re.compile(r"([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)")
front_end = {"nwell.1", "nwell.2a", "hvtp.1", "hvtp.2"}


def read_markers(path):
    report = parse(path)
    assert report.findtext("top-cell") == "morphcore_soc", path
    names = {cat.findtext("name") for cat in report.findall("categories/category")}
    assert {"m4.2", "via4.2", "m3.6"} <= names, path
    entries = Counter()
    hits = {b["name"]: Counter() for b in banks}
    for item in report.findall("items/item"):
        rule = item.findtext("category").strip("'")
        if rule in front_end:
            continue
        vals = tuple(v.text for v in item.findall("values/value"))
        signature = (rule, item.findtext("cell"), vals)
        entries[signature] += 1
        pts = [(float(x) * 1000, float(y) * 1000) for text in vals for x, y in coordinate.findall(text)]
        if pts:
            for bank in banks:
                a, b, c, d = bank["bbox_dbu"]
                if any(a - 5000 <= x <= c + 5000 and b - 5000 <= y <= d + 5000 for x, y in pts):
                    hits[bank["name"]][rule] += 1
    return entries, hits


def by_rule(entries):
    result = Counter()
    for (rule, _, _), count in entries.items():
        result[rule] += count
    return dict(sorted(result.items()))


old, old_by_bank = read_markers(baseline)
new, new_by_bank = read_markers(candidate)
removed = old - new
added = new - old
result = {
    "before": by_rule(old), "after": by_rule(new),
    "removed": by_rule(removed), "added": by_rule(added),
    "added_markers": [{"rule": k[0], "cell": k[1], "geometry": k[2], "count": n}
                      for k, n in added.items()],
    "before_near_macros": old_by_bank, "after_near_macros": new_by_bank,
}
output.write_text(json.dumps(result, indent=2) + "\n")
print({k: result[k] for k in ("before", "after", "removed", "added")})
