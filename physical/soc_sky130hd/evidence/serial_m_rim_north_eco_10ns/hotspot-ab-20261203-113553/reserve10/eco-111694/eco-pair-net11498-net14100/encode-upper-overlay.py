"""Translate the one-net DEF wire to OpenDB encoder calls."""
import re
import sys
from pathlib import Path

folder = Path(sys.argv[1])
script = []
for line in (folder / "net14100-upper.def").read_text().splitlines():
    match = re.fullmatch(r"\s*(?:\+ ROUTED|NEW) (li1|met[1-5]) (.*?)[ ;]*", line)
    if not match:
        continue
    layer, rest = match.groups()
    script.append(f'$encoder newPath [$tech findLayer {layer}] ROUTED')
    x = y = None
    while rest.startswith("("):
        point = re.match(r"\(\s*(\d+|\*)\s+(\d+|\*)(?:\s+(\d+))?\s*\)\s*", rest)
        assert point, rest
        a,b,extension = point.groups()
        if a != "*": x = int(a)
        if b != "*": y = int(b)
        assert x is not None and y is not None
        script.append(f"$encoder addPoint {x} {y}" + (f" {extension}" if extension else ""))
        rest = rest[point.end():]
    if not rest:
        continue
    if re.fullmatch(r"\w+", rest):
        script.append(f"add_via $tech $b $encoder {rest}")
    else:
        rect = re.fullmatch(r"RECT \( (-?\d+) (-?\d+) (-?\d+) (-?\d+) \)", rest)
        assert rect, rest
        script.append("$encoder addRect " + " ".join(rect.groups()))
assert len(script) > 500
(folder / "encode-net14100-upper.tcl").write_text("\n".join(script) + "\n")
