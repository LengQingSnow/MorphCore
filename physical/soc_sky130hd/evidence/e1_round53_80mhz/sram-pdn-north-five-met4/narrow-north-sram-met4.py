"""Narrow only the selected north-bank met4 pads touched by measured VSS-row markers."""

import argparse
from collections import Counter
import json
from pathlib import Path
import re
from xml.etree.ElementTree import parse


SITE = re.compile(r"\( (-?\d+) (-?\d+) \)")
EDGE = re.compile(r"\(([^()]+)\)")
POINT = re.compile(r"(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)")
PAD = re.compile(r"(?P<layer>\bmet4 )(?P<width>\d+)(?= \+ SHAPE DRCFILL\b)")
SOURCE_Y = 1874080


def marker_edges(report, left, right):
    root = parse(report)
    assert root.findtext("top-cell") == "morphcore_soc"
    for item in root.findall("items/item"):
        if item.findtext("category").strip("'") != "m4.2" or item.findtext("cell") != "morphcore_soc":
            continue
        value = item.findtext("values/value")
        coords = [
            [(round(float(x) * 1000), round(float(y) * 1000)) for x, y in POINT.findall(group)]
            for group in EDGE.findall(value)
        ]
        assert len(coords) == 2 and all(len(c) == 2 for c in coords), value
        x, y = [sum(axis) / 4 for axis in zip(*(p for edge in coords for p in edge))]
        if left <= x <= right and abs(y - SOURCE_Y) <= 5000:
            yield coords


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("plan", type=Path)
    parser.add_argument("reference_drc", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--width", type=int, default=400, help="patch width in DBU")
    parser.add_argument("--banks", nargs="+", type=int, default=[6])
    args = parser.parse_args()
    assert 300 <= args.width < 1180 and args.width % 10 == 0

    assert len(set(args.banks)) == len(args.banks) and set(args.banks) <= set(range(6, 11))
    by_name = {b["name"]: b for b in json.loads(args.plan.read_text())["banks"]}
    sites = set()
    edges = []
    banks = []
    for number in args.banks:
        bank = by_name[rf"memory.g_bank\[{number}\].u_mem"]
        left, _, right, _ = bank["bbox_dbu"]
        selected = {(x, y + dy) for net, x, y, dy in bank["contacts"]
                    if net == "VSS" and abs(y - SOURCE_Y) <= 100}
        marked = list(marker_edges(args.reference_drc, left, right))
        assert len(marked) == 100 and sites.isdisjoint(selected)
        sites.update(selected)
        edges.extend(marked)
        banks.append(dict(number=number, name=bank["name"], x_range_dbu=[left, right],
                          contacts=len(selected), reference_markers=len(marked)))
    in_vss = False
    pads = {}
    with args.source.open(encoding="ascii") as f:
        in_special = False
        for no, line in enumerate(f, 1):
            text = line.strip()
            if text.startswith("SPECIALNETS "):
                in_special = True
            if not in_special:
                continue
            if text == "END SPECIALNETS":
                break
            if text.startswith("- "):
                in_vss = text.split()[1] == "VSS"
            if not in_vss or not (match := PAD.search(text)):
                continue
            (x, y1), (x1, y2) = [tuple(map(int, p)) for p in SITE.findall(text)]
            if x == x1 and (x, (y1 + y2) // 2) in sites:
                assert (x, min(y1, y2), max(y1, y2)) not in pads
                pads[(x, min(y1, y2), max(y1, y2))] = (no, int(match["width"]))

    assert len(pads) == len(sites)
    edits = Counter()
    for mark in edges:
        for (x, start), (end_x, end_y) in mark:
            assert x == end_x
            y = (start + end_y) / 2
            matched = []
            for (center, low, high), (no, width) in pads.items():
                if abs(center - x) == width // 2 and low - width // 2 <= y <= high + width // 2:
                    assert width == 1180 and (high - low) * args.width >= 240000, (no, width)
                    matched.append(no)
            assert len(matched) == 1, (mark, matched)
            edits[matched[0]] += 1

    args.output.mkdir()
    changes = []
    destination = args.output / "soc-pdn.def"
    with args.source.open(encoding="ascii") as source, destination.open("w", encoding="ascii", newline="\n") as out:
        for no, line in enumerate(source, 1):
            if no in edits:
                updated, n = PAD.subn(r"\g<layer>" + str(args.width), line)
                assert n == 1 and updated != line, no
                changes.append({"def_line": no, "before": line.strip(), "after": updated.strip(),
                                "marker_edge_count": edits[no]})
                line = updated
            out.write(line)
    assert len(changes) == len(edits)
    result = dict(banks=banks, rail="VSS", row_y_dbu=SOURCE_Y, contacts=len(sites), reference_markers=len(edges),
                  width_before_dbu=1180, width_after_dbu=args.width, edited_patches=len(changes), changes=changes)
    (args.output / "patch-changes.json").write_text(json.dumps(result, indent=2) + "\n")
    print({k: v for k, v in result.items() if k != "changes"}, flush=True)


if __name__ == "__main__":
    main()
