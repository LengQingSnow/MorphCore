"""Prepare a physical SKY130HD diode candidate from measured wire ratios."""

from collections import Counter
import json
from math import ceil
from pathlib import Path
import re
import sys


def area_for_ratio(points, measured):
    for (left_x, left_y), (right_x, right_y) in zip(points, points[1:]):
        if left_y <= measured <= right_y and left_y < right_y:
            return left_x + (measured - left_y) * (right_x - left_x) / (right_y - left_y)
    return points[-1][0] if measured > points[-1][1] else 0.0


def load_rules(tlef):
    names = re.compile(r"^LAYER (\w+)\s*$")
    table = re.compile(r"^\s*(ANTENNADIFFSIDEAREARATIO|ANTENNADIFFAREARATIO)\s+PWL\s+(.*?);")
    points = re.compile(r"\(\s*([0-9.]+)\s+([0-9.]+)\s*\)")
    rules = {}
    for line in tlef.read_text().splitlines():
        if match := names.match(line):
            layer = match[1]
        if match := table.match(line):
            rules[layer, match[1]] = [(float(a), float(b)) for a, b in points.findall(match[2])]
    return rules


def load_targets(report, electrical, rules, diffusion, deferred_nets):
    # These SRAM ports get a buffer instead of additional diode input load.
    slew = electrical.read_text().split("max capacitance", 1)[0]
    buffered = set(re.findall(r"^\s*(\S+\.u_mem/\S+)\s+.+\(VIOLATED\)$", slew, re.M))
    actual = None
    by_gate = {}
    deferred = Counter()
    for line in report.read_text().splitlines():
        line = line.strip()
        if line.startswith("Net: "):
            net = line[5:]
        elif line.startswith("Pin: "):
            pin = line[5:].split(" (")[0].strip()
        elif line.startswith("Layer: "):
            layer = line[7:]
        elif m := re.match(r"(Partial|Cumulative) area ratio:\s+([0-9.]+)", line):
            actual = float(m[2])
        elif line.endswith("(VIOLATED)"):
            assert actual is not None
            if net.replace("\\", "") in deferred_nets:
                deferred["joint electrical or clock repair"] += 1
                continue
            if pin.replace("\\", "") in buffered:
                deferred["SRAM local buffering"] += 1
                continue
            limit = float(line.split()[2])
            rule = "ANTENNADIFFSIDEAREARATIO" if "Side area" in line else "ANTENNADIFFAREARATIO"
            if (layer, rule) not in rules or "Cumulative" in line:
                deferred["needs routing change"] += 1
                continue
            curve = rules[layer, rule]
            requested = area_for_ratio(curve, actual * 1.08) - area_for_ratio(curve, limit)
            # Excessive diode loading is evaluated after the first physical pass.
            count = max(1, min(4, ceil(requested / diffusion)))
            key = net, pin
            by_gate[key] = max(by_gate.get(key, 0), count)
    return by_gate, deferred


report, electrical, tlef, cells, output = map(Path, sys.argv[1:6])
deferred_nets = set(Path(sys.argv[6]).read_text().splitlines()) if len(sys.argv) == 7 else set()
diode = cells.read_text().split("MACRO sky130_fd_sc_hd__diode_2\n", 1)[1].split("END DIODE", 1)[0]
diffusion = float(re.search(r"ANTENNADIFFAREA\s+([0-9.]+)", diode)[1])
targets, deferred = load_targets(report, electrical, load_rules(tlef), diffusion, deferred_nets)
assert targets and all("/" in pin for _, pin in targets)
output.write_text("".join(f"{net}\t{pin}\t{count}\n" for (net, pin), count in sorted(targets.items())))
print(json.dumps({"nets": len({net for net, _ in targets}), "gates": len(targets),
                  "diodes": sum(targets.values()), "deferred_markers": deferred}, indent=2))
