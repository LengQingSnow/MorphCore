"""Summarize one OpenROAD global-route congestion report without modifying it."""
from collections import Counter
from pathlib import Path
import argparse
import json
import re

parser = argparse.ArgumentParser()
parser.add_argument("report", type=Path)
args = parser.parse_args()
text = args.report.read_text()
items = re.findall(
    r"violation type: (\w+) congestion\n\s*srcs:[^\n]*\n\s*comment: "
    r"capacity:(\d+) usage:(\d+) congestion:(\d+)\n\s*bbox = "
    r"\(([\d.]+), ([\d.]+)\) - \(([\d.]+), ([\d.]+)\)",
    text,
)
if len(items) != text.count("violation type:"):
    raise ValueError("A report entry could not be parsed.")
by_y = Counter()
by_dir = Counter()
for direction, capacity, usage, overflow, x0, y0, x1, y1 in items:
    n = int(overflow)
    if int(usage) - int(capacity) != n:
        raise ValueError(f"Resource count mismatch at {x0}, {y0}.")
    by_y[round(float(y0), 4)] += n
    by_dir[direction] += n
print(json.dumps({"markers": len(items), "local_excess_total": sum(by_dir.values()),
                  "direction": by_dir, "excess_by_south_edge_um": by_y.most_common()},
                 indent=2))
