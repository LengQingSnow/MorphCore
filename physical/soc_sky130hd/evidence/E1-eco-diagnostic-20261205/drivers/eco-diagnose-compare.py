from collections import Counter
import json
from pathlib import Path
import re


def inspect_def(path):
    # Compare explicit signal-wire segments by layer and unordered endpoints.
    route = re.compile(r"^(?:\+ (?:ROUTED|FIXED|COVER)|NEW) (\w+) (.*)")
    point = re.compile(r"\(\s*(-?\d+|\*)\s+(-?\d+|\*)(?:\s+-?\d+)?\s*\)\s*")
    components = {}
    net_segments = {}
    section = None
    active_segments = None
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
                name = line.split()[1]
                components[name] = line
            if section != "nets":
                continue
            if line.startswith("- "):
                net = line.split()[1]
                active_segments = net_segments[net] = Counter()
            match = route.match(line)
            if not match:
                continue
            assert active_segments is not None
            layer, rest = match.groups()
            previous = None
            while (coordinate := point.match(rest)):
                x, y = coordinate.groups()
                assert previous is not None or (x != "*" and y != "*")
                current = (previous[0] if x == "*" else int(x), previous[1] if y == "*" else int(y))
                if previous is not None and previous != current:
                    active_segments[(layer, *sorted((previous, current)))] += 1
                previous = current
                rest = rest[coordinate.end():]
    assert len(components) > 80000 and len(net_segments) > 60000
    return components, net_segments


before_components, before = inspect_def(Path("/tmp/baseline.def"))
after_components, after = inspect_def(Path("/tmp/control.def"))
changed = sorted(net for net in before.keys() & after.keys() if before[net] != after[net])
report = Path("/out/control-drc.rpt").read_text()
types = Counter(re.findall(r"^violation type: (.+)$", report, re.M))
layers = Counter(re.findall(r"on Layer (\S+)\s*$", report, re.M))
result = {
    "component_def_records_before": len(before_components),
    "component_def_records_after": len(after_components),
    "changed_component_records": sum(before_components.get(op) != after_components.get(op)
                                     for op in before_components.keys() | after_components.keys()),
    "net_def_records_before": len(before),
    "net_def_records_after": len(after),
    "nets_with_changed_planar_segment_multisets": len(changed),
    "changed_net_examples": changed[:20],
    "added_nets": len(after.keys() - before.keys()),
    "removed_nets": len(before.keys() - after.keys()),
    "drc_types": dict(types),
    "drc_layers": dict(layers),
}
print(json.dumps(result, indent=2), flush=True)
(Path("/out") / "control-geometry-diff.json").write_text(json.dumps(result, indent=2) + "\n")
