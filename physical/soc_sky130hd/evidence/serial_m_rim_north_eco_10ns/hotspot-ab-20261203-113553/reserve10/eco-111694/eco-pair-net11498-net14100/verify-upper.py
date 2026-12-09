"""Verify connectivity, DEF scope and both local DRC windows."""
import re
import sys
from pathlib import Path

root, folder = map(Path, sys.argv[1:])
source = (folder / "compare-v3.py").read_text()
source = source[:source.index("names=(")]
source = source.replace("sys.argv[1:3]", "sys.argv[1:]").replace("variant = sys.argv[3]", "")
exec(source)
names = ("net14100",)
before_hash, before = read_def(folder / "before.def", names)
after_hash, after = read_def(folder / "after-upper.def", names)
print("Outside net14100 byte-identical:", before_hash == after_hash)
assert before_hash == after_hash
old, new = before["net14100"], after["net14100"]
terminal_pattern = r"\( (\w+) (\w+) \)"
terminals = lambda route: set(re.findall(terminal_pattern, " ".join(route[:next(i for i,l in enumerate(route) if l.startswith("+ ROUTED "))])))
assert terminals(old) == terminals(new) and len(terminals(new)) == 40
old_graph, old_groups, old_access = route_graph(old)
new_graph, new_groups, new_access = route_graph(new)
assert len(old_graph) == len(new_graph) == len(old_groups) == len(new_groups) == 1
assert old_access == new_access and len(new_access) == 40
print("Connectivity: 1 connected centerline component, 40 unchanged terminal names and 40 unchanged li1 access sites.")
drop = Counter(old) - Counter(new)
add = Counter(new) - Counter(old)
shape = re.compile(r"(?:NEW|\+ ROUTED) (met\d+) \( (\d+) (\d+) \) \( (\d+|\*) (\d+|\*) \)")
def route_delta(rows):
    lengths = Counter()
    for row, count in rows.items():
        match = shape.fullmatch(row.rstrip("; "))
        if not match:
            continue
        layer, x, y, u, v = match.groups()
        lengths[layer] += count * (abs(int(x)-int(x if u=="*" else u))+abs(int(y)-int(y if v=="*" else v)))
    return dict(lengths)
print("Removed centerline DBU:", route_delta(drop))
print("Added centerline DBU:", route_delta(add))
for window, oldfile, newfile in (
    ("hotspot", "before-local.rpt", "upper-after-hotspot.rpt"),
    ("corridor", "upper-before-corridor.rpt", "upper-after-corridor.rpt"),
):
    a = load_report(folder / oldfile)[0]
    b = load_report(folder / newfile)[0]
    print(f"{window} DRC {sum(a.values())} -> {sum(b.values())}; new markers {sum((b-a).values())}")
    assert not (b-a), list((b-a).items())
    if window == "hotspot":
        def count_target(rows):
            return sum(n for (rule,layer,nets,_),n in rows.items()
                       if (rule,layer,nets) == ("Short","met1",("net:net11498","net:net14100")))
        print(f"target met1 shorts {count_target(a)} -> {count_target(b)}")
        assert count_target(a) == 29 and count_target(b) == 0
print("LOCAL_ECO_PASS")
