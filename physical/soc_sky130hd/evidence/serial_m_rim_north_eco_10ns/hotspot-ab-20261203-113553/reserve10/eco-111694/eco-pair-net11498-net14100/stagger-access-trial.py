import re
from pathlib import Path

folder = Path("/out")
changes = {
    "net11498": {
        "NEW met1 ( 1251890 735590 ) ( * 735920 )": [
            "NEW met1 ( 1251890 735800 ) ( * 735920 )",
        ],
        "NEW li1 ( 1251890 735590 ) L1M1_PR_MR": [
            "NEW li1 ( 1251890 735590 ) ( * 735800 )",
            "NEW li1 ( 1251890 735800 ) L1M1_PR_MR",
        ],
    },
    "net11538": {
        "NEW met1 ( 1252350 734910 ) ( * 735250 )": [
            "NEW met1 ( 1252350 734910 ) ( * 735130 )",
        ],
        "NEW li1 ( 1252350 735250 ) L1M1_PR_MR": [
            "NEW li1 ( 1252350 735130 ) ( * 735250 )",
            "NEW li1 ( 1252350 735130 ) L1M1_PR_MR",
        ],
    },
    "net14100": {
        "NEW met1 ( 1250870 735250 ) ( 1252810 * )": [
            "NEW met1 ( 1250870 735250 ) ( 1251810 * )",
            "NEW met1 ( 1251810 735250 ) ( * 735465 )",
            "NEW met1 ( 1251810 735465 ) ( 1252810 * )",
        ],
        "NEW met1 ( 1252810 735250 ) M1M2_PR": [
            "NEW met1 ( 1252810 735465 ) M1M2_PR",
        ],
    },
}

def target_rows(path, name):
    with path.open() as source:
        for line in source:
            if line.lstrip().startswith(f"- {name} "):
                break
        else:
            raise ValueError(f"Missing {name} in {path}")
        for line in source:
            yield line.strip()
            if line.rstrip().endswith(";"):
                break

for name, replacements in changes.items():
    path = folder / ("net14100-v2.def" if name == "net14100" else "before.def")
    seen = set()
    lines = []
    for row in target_rows(path, name):
        if row in replacements:
            assert row not in seen, row
            seen.add(row)
        lines.extend(replacements.get(row, [row]))
    assert seen == replacements.keys(), (name, seen)
    script = []
    for row in lines:
        match = re.fullmatch(r"(?:\+ ROUTED|NEW) (li1|met[1-5]) (.*?)[ ;]*", row)
        if not match:
            continue
        layer, rest = match.groups()
        script.append(f"$encoder newPath [$tech findLayer {layer}] ROUTED")
        x = y = None
        while rest.startswith("("):
            point = re.match(r"\(\s*(\d+|\*)\s+(\d+|\*)(?:\s+(\d+))?\s*\)\s*", rest)
            assert point, rest
            a, b, extension = point.groups()
            if a != "*":
                x = int(a)
            if b != "*":
                y = int(b)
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
    (folder / f"encode-{name}-v5.tcl").write_text("\n".join(script) + "\n")
