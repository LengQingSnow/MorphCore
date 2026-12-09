"""Tie reported round-48 electrical violations to actual DEF networks."""

from collections import Counter, defaultdict
import json
from pathlib import Path
import re
import sys


def electrical(path):
    failures = defaultdict(list)
    rule = None
    for line in path.read_text().splitlines():
        if line.strip() in {"max slew", "max capacitance"}:
            rule = line.strip()
        if line.rstrip().endswith("(VIOLATED)"):
            pin, limit, measured, slack, _ = line.split()
            failures[pin].append({"rule": rule, "limit": float(limit),
                                  "measured": float(measured), "slack": float(slack)})
    return failures


def antenna(path):
    nets = set()
    for line in path.read_text().splitlines():
        if line.startswith("Net: "):
            net = line[5:].strip().replace("\\", "")
        if line.rstrip().endswith("(VIOLATED)"):
            nets.add(net)
    return nets


def connections(path, wanted):
    results = {}
    start = re.compile(r"^\s*-\s+(\S+)\s")
    endpoint = re.compile(r"\(\s*(\S+)\s+(\S+)\s*\)")

    def collect(header):
        if not header:
            return
        name = start.match(header)[1]
        pins = [f"{inst}/{pin}" if inst != "PIN" else pin
                for inst, pin in endpoint.findall(header.partition("+")[0])]
        pins = [pin.replace("\\", "") for pin in pins]
        relevant = [pin for pin in pins if pin in wanted]
        if relevant:
            results[name.replace("\\", "")] = (relevant, pins)

    with path.open() as stream:
        for line in stream:
            if line.startswith("NETS "):
                break
        header = ""
        for line in stream:
            if start.match(line) or line.startswith("END NETS"):
                collect(header)
                header = line if not line.startswith("END NETS") else ""
            elif header and "+" not in header:
                header += line
            if line.startswith("END NETS"):
                break
    return results


directory, grt_antenna, grt_electrical = map(Path, sys.argv[1:])
failures = electrical(directory / "sta-slew-cap-violators.rpt")
grt_failures = electrical(grt_electrical)
grt = antenna(grt_antenna)
drt = antenna(directory / "antenna.rpt")
affected = connections(directory / "6_final.def", failures)
mapped = {pin for relevant, _ in affected.values() for pin in relevant}
metrics = Counter(item["rule"] for records in failures.values() for item in records)
on_sram = Counter(item["rule"] for pin, records in failures.items() if ".u_mem/" in pin for item in records)
details = [{"net": name, "terminals": len(pins), "antenna": name in drt,
            "violations": [{"pin": pin, **violation, "pin_seen_in_grt": pin in grt_failures}
                           for pin in relevant for violation in failures[pin]], "endpoint_names": pins}
           for name, (relevant, pins) in affected.items()]
details.sort(key=lambda row: min(item["slack"] for item in row["violations"]))
print(json.dumps({"violations": metrics, "on_sram_pins": on_sram, "unique_electrical_nets": len(affected),
                  "grt_electrical_violations": sum(map(len, grt_failures.values())),
                  "post_route_electrical_pins_also_in_grt": len(failures.keys() & grt_failures.keys()),
                  "unmapped_electrical_pins": sorted(failures.keys() - mapped),
                  "grt_antenna_nets": len(grt), "drt_antenna_nets": len(drt),
                  "drt_antenna_not_flagged_in_final_grt": len(drt - grt),
                  "nets_with_both_antenna_and_electrical": sorted(affected.keys() & drt),
                  "electrical_nets": details}, indent=2))
