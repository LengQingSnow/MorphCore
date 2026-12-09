"""Encode a trial's historical DEF overlays for OpenDB."""
import re
import sys
from pathlib import Path

folder=Path("/out")
def encode(path):
    rows=[]
    for line in path.read_text().splitlines():
        match=re.fullmatch(r"\s*(?:\+ ROUTED|NEW) (li1|met[1-5]) (.*?)[ ;]*",line)
        if not match:
            continue
        layer,rest=match.groups()
        rows.append(f'$encoder newPath [$tech findLayer {layer}] ROUTED')
        x=y=None
        while rest.startswith("("):
            point=re.match(r"\(\s*(\d+|\*)\s+(\d+|\*)(?:\s+(\d+))?\s*\)\s*",rest)
            assert point,rest
            a,b,ext=point.groups()
            x=x if a=="*" else int(a)
            y=y if b=="*" else int(b)
            assert x is not None and y is not None
            rows.append(f"$encoder addPoint {x} {y}"+(f" {ext}" if ext else ""))
            rest=rest[point.end():]
        if rest:
            if re.fullmatch(r"\w+",rest):
                rows.append(f"add_via $tech $block $encoder {rest}")
            else:
                rect=re.fullmatch(r"RECT \( (-?\d+) (-?\d+) (-?\d+) (-?\d+) \)",rest)
                assert rect, rest
                rows.append("$encoder addRect "+" ".join(rect.groups()))
    assert rows,path
    return rows

for overlay in sys.argv[1:]:
    k=folder/overlay
    k.with_suffix(".tcl").write_text("\n".join(encode(k))+"\n")
