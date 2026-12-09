from collections import Counter
from hashlib import sha256
import json
import math
import os
from pathlib import Path
import re
import subprocess
import sys


OUT = Path("/out")
BINARY = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
CLOCK_NETS = {"SRAM_CLK_LEAF_6_OUT14307", "SRAM_CLK_LEAF_7_OUT14308"}
ROUTE = re.compile(r"^(?:\+ (?:ROUTED|FIXED|COVER)|NEW) (\w+) (.*)")
POINT = re.compile(r"\(\s*(-?\d+|\*)\s+(-?\d+|\*)(?:\s+(-?\d+))?\s*\)\s*")


def inspect_def(path):
    section = None
    active_net = None
    components = {}
    net_parts = {}
    with path.open() as source:
        for line in source:
            if line.startswith("COMPONENTS "):
                section = "components"
            elif line.startswith("NETS "):
                section = "nets"
            elif line.startswith("END COMPONENTS"):
                section = None
            elif line.startswith("END NETS"):
                break
            line = line.strip()
            if section == "components" and line.startswith("- "):
                components[line.split()[1]] = line
            if section != "nets":
                continue
            if line.startswith("- "):
                active_net = line.split()[1]
                net_parts[active_net] = {"segments": Counter(), "other": Counter()}
            match = ROUTE.match(line)
            if not match:
                continue
            layer, rest = match.groups()
            parts = net_parts[active_net]
            previous = None
            while (coordinate := POINT.match(rest)):
                x, y, extension = coordinate.groups()
                assert previous is not None or (x != "*" and y != "*")
                current = (previous[0] if x == "*" else int(x), previous[1] if y == "*" else int(y), extension or "")
                if previous is not None and previous[:2] != current[:2]:
                    parts["segments"][(layer, *sorted((previous, current)))] += 1
                previous = current
                rest = rest[coordinate.end():]
            tail = rest.rstrip("; ").split()
            if tail:
                parts["other"][(layer, previous or (), " ".join(tail))] += 1
    assert len(components) == 89852 and len(net_parts) == 69020
    return components, net_parts


def digest(parts):
    return sha256(repr(tuple((kind, sorted(items.items())) for kind, items in parts.items())).encode()).hexdigest()


def encode_geometry(parts):
    totals = Counter()
    for (layer, a, b), amount in parts["segments"].items():
        totals[layer] += amount * (abs(a[0] - b[0]) + abs(a[1] - b[1]))
    return {
        "length_um": {layer: dbu / 1000 for layer, dbu in sorted(totals.items())},
        "planar": [(*shape, amount) for shape, amount in sorted(parts["segments"].items())],
        "via_and_other_records": [(*shape, amount) for shape, amount in sorted(parts["other"].items())],
    }


def audit_snapshot(round_no, odb, drc_count, drc_report):
    result_dir = OUT / "checks"
    export_path = Path(f"/tmp/morphcore-audit-{round_no}.def")
    audit_log = result_dir / f"round-{round_no}-reload.log"
    env = dict(os.environ, AUDIT_ODB=str(odb), AUDIT_DEF=str(export_path))
    with audit_log.open("w") as log:
        subprocess.run([BINARY, "-no_init", "-threads", "2", "-exit", "/drivers/continue-inspect.tcl"],
                       env=env, stdout=log, stderr=subprocess.STDOUT, check=True)
    log_text = audit_log.read_text()
    marker = re.search(r"^SNAPSHOT_CONNECTIVITY ([01])$", log_text, re.M)
    if marker is None or re.search(r"\[ERROR(?:\s|\])|FATAL", log_text):
        raise ValueError(f"Snapshot validation error: {audit_log}")
    connectivity = int(marker.group(1))
    components, net_parts = inspect_def(export_path)
    export_path.unlink()
    records = {n: digest(p) for n, p in net_parts.items()}
    clock_geometry = {n: encode_geometry(net_parts[n]) for n in sorted(CLOCK_NETS)}
    (result_dir / f"round-{round_no}-clock-geometry.json").write_text(
        json.dumps(clock_geometry, indent=2) + "\n"
    )
    component_digest = sha256(repr(sorted(components.items())).encode()).hexdigest()
    entry = {
        "round": round_no,
        "router_drc": drc_count,
        "connectivity": connectivity,
        "snapshot": str(odb),
        "component_digest": component_digest,
        "clock_nets": {n: g["length_um"] for n, g in clock_geometry.items()},
        "drc_1010": False,
    }
    found = drc_report.is_file()
    if found:
        drc = drc_report.read_text()
        entry["drc_types"] = dict(Counter(re.findall(r"^violation type: (.+)$", drc, re.M)))
        entry["drc_layers"] = dict(Counter(re.findall(r"on Layer (\S+)\s*$", drc, re.M)))
        entry["drc_marker_count"] = sum(entry["drc_types"].values())
    if round_no and not found and drc_count:
        entry["marker_report_warning"] = f"Nonempty marker report not found: {drc_report}"

    decision = "continue"
    if round_no:
        reference = next(r for r in range(round_no - 1, -1, -1)
                         if (result_dir / f"round-{r}-net-signatures.json").is_file())
        previous = json.loads((result_dir / f"round-{reference}-net-signatures.json").read_text())
        status = json.loads((result_dir / f"round-{reference}.json").read_text())
        changed = sorted(n for n in records.keys() | previous.keys() if records.get(n) != previous.get(n))
        (result_dir / f"round-{round_no}-changed-nets.txt").write_text("\n".join(changed) + "\n")
        entry["changed_net_count"] = len(changed)
        entry["reference_round"] = reference
        entry["changed_clock_nets"] = [n for n in sorted(CLOCK_NETS) if n in changed]
        entry["changed_component_records"] = component_digest != status["component_digest"]
        if records.keys() != previous.keys() or entry["changed_component_records"]:
            decision = "logical_or_placement_change"
        if round_no >= 2:
            prev_count = status["router_drc"]
            entry["worsening_threshold"] = min(prev_count + max(10, math.ceil(prev_count * 0.20)), 117)
            if drc_count >= entry["worsening_threshold"]:
                decision = "drc_worsened"
            if not drc_count:
                decision = "drc_zero"
            if drc_count and entry.get("drc_marker_count") != drc_count:
                decision = "marker_count_unverified"
    if not connectivity:
        decision = "connectivity_failed"
    entry["decision"] = decision
    (result_dir / f"round-{round_no}-net-signatures.json").write_text(json.dumps(records) + "\n")
    (result_dir / f"round-{round_no}.json").write_text(json.dumps(entry, indent=2) + "\n")
    print(decision, flush=True)


if __name__ == "__main__":
    audit_snapshot(int(sys.argv[1]), Path(sys.argv[2]), int(sys.argv[3]), Path(sys.argv[4]))
