"""Summarize completed TritonRoute passes from the original ORFS console log."""
import argparse
import csv
import re
import sys
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("log", type=Path)
args = parser.parse_args()
columns = ["routing_call", "iteration", "violations", "wall", "peak_MB_reported", "wire_um", "vias"]
writer = csv.DictWriter(sys.stdout, fieldnames=columns, lineterminator="\n")
writer.writeheader()
call = 0
row = {}
for line in args.log.read_text(errors="replace").splitlines():
    start = re.search(r"Start (\d+)(?:st|nd|rd|th) optimization iteration", line)
    if start:
        if "violations" in row:
            writer.writerow(row)
        index = int(start.group(1))
        if index == 0:
            call += 1
        row = {"routing_call": call, "iteration": index}
    elif (m := re.search(r"Number of violations = (\d+)\.", line)) and row:
        row["violations"] = m.group(1)
    elif "violations" in row:
        if (m := re.search(r"elapsed time = ([\d:]+), memory = [\d.]+ \(MB\), peak = ([\d.]+)", line)) and "wall" not in row:
            row["wall"], row["peak_MB_reported"] = m.groups()
        elif (m := re.search(r"^Total wire length = (\d+) um\.", line)):
            row["wire_um"] = m.group(1)
        elif (m := re.search(r"^Total number of vias = (\d+)\.", line)):
            row["vias"] = m.group(1)
if "violations" in row:
    writer.writerow(row)
