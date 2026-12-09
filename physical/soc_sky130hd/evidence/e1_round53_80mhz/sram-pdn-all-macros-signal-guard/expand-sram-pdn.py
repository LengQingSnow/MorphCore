"""Apply the validated SRAM stagger to a DEF copy and record every changed contact."""

import argparse
from bisect import bisect_left, bisect_right
from collections import Counter, defaultdict
from itertools import pairwise
import json
import math
from pathlib import Path
import re


COORD = re.compile(r"\(\s*(-?\d+)\s+(-?\d+)\s*\)")
POINT = re.compile(r"^\(\s*(-?\d+|\*)\s+(-?\d+|\*)(?:\s+-?\d+)?\s*\)\s*")
MACRO = re.compile(r"^- (\S+) sram22_256x32m4w8 \+ FIXED \( (\d+) (\d+) \) (\S+) ;$")
SPACING = {"met4": 300, "met3": 300, "via4": 800, "via3": 200, "via2": 200}
SIGNAL_SPACING = {**SPACING, "met2": 140}
OFFSETS = (0, 2720, -2720, 2040, -2040, 3400, -3400)
FINE_OFFSETS = tuple(v for step in range(170, 4421, 170) for v in (step, -step))
MAX_FRONTIER = 64


def via_parameters(line, name, count):
    match = re.search(rf"\+ {name} ((?:-?\d+\s+){{{count}}})", line)
    return tuple(map(int, match[1].split())) if match else None


def via_geometry(line):
    cut = via_parameters(line, "CUTSIZE", 2)
    if not cut:
        return None
    xs, ys = via_parameters(line, "CUTSPACING", 2) or (0, 0)
    nr, nc = via_parameters(line, "ROWCOL", 2) or (1, 1)
    x, y = via_parameters(line, "ORIGIN", 2) or (0, 0)
    offsets = via_parameters(line, "OFFSET", 4) or (0, 0, 0, 0)
    enc = via_parameters(line, "ENCLOSURE", 4)
    w = cut[0] * nc + xs * (nc - 1)
    h = cut[1] * nr + ys * (nr - 1)
    assert not (w % 2 or h % 2), line
    box = (x - w // 2, y - h // 2, x + w // 2, y + h // 2)
    pads = tuple(
        (box[0] - ex + ox, box[1] - ey + oy, box[2] + ex + ox, box[3] + ey + oy)
        for ex, ey, ox, oy in zip(enc[::2], enc[1::2], offsets[::2], offsets[1::2])
    )
    return (box, *pads)


def union_box(a, b):
    return (min(a[0], b[0]), min(a[1], b[1]), max(a[2], b[2]), max(a[3], b[3]))


def distance_sq(a, b):
    dx = max(0, a[0] - b[2], b[0] - a[2])
    dy = max(0, a[1] - b[3], b[1] - a[3])
    return dx * dx + dy * dy


def translate(box, x, y):
    return (x + box[0], y + box[1], x + box[2], y + box[3])


def buckets(box, halo=0):
    unit = 10000
    l, b, r, t = box
    return [(x, y) for x in range((l - halo) // unit, (r + halo) // unit + 1)
            for y in range((b - halo) // unit, (t + halo) // unit + 1)]


def signal_obstacles(shapes):
    result = defaultdict(set)
    for layer, boxes in shapes.items():
        for box in map(tuple, boxes):
            for bucket in buckets(box):
                result[layer, bucket].add(box)
    return result


def lef_ports(path):
    ports = defaultdict(list)
    current = None
    for line in path.read_text().splitlines():
        words = line.replace(";", "").split()
        if not words:
            continue
        if words[0] == "SIZE":
            w, h = (round(float(words[i]) * 1000) for i in (1, 3))
        if words[0] == "PIN":
            current = words[1] if words[1] in {"vdd", "vss"} else None
        if not current:
            continue
        if words[:2] == ["END", current]:
            current = None
        if words[0] == "LAYER":
            layer = words[1]
        if words[0] == "RECT" and layer == "met2":
            ports[current.upper()].append(tuple(round(float(v) * 1000) for v in words[1:5]))
    return w, h, ports


def plane_m5(line):
    match = re.match(r"^(?:\+ (?:ROUTED|FIXED|COVER)|NEW) met5\s+(.*)$", line)
    if not match:
        return []
    tail = match[1]
    points = []
    while hit := POINT.match(tail):
        points.append(tuple(points[-1][i] if word == "*" else int(word)
                            for i, word in enumerate(hit.groups())))
        tail = tail[hit.end():]
    if not points:
        raise ValueError(f"Unsupported M5 route {line}")
    segments = [(min(x, u) - 800, min(y, v) - 800, max(x, u) + 800, max(y, v) + 800)
                for (x, y), (u, v) in pairwise(points) if (x, y) != (u, v)]
    if len(points) == 1 and tail:
        x, y = points[0]
        segments.append((x - 800, y - 800, x + 800, y + 800))
    return segments


def load_def(path, w, h):
    banks = {}
    vias = {}
    overlays = {}
    by_bank = defaultdict(lambda: defaultdict(dict))
    fill_by_bank = defaultdict(lambda: defaultdict(list))
    signal = []
    section = None
    rail = None
    with path.open(encoding="ascii") as f:
        for no, line in enumerate(f):
            s = line.strip()
            if s.startswith(("VIAS ", "SPECIALNETS ", "NETS ")):
                section = s.split()[0]
                continue
            if s in {"END VIAS", "END SPECIALNETS", "END NETS"}:
                section = None
                continue
            if match := MACRO.match(s):
                name, x, y, orientation = match.groups()
                assert orientation == "W", (name, orientation)
                x, y = int(x), int(y)
                banks[name] = (x, y, x + h, y + w)
            if section == "VIAS" and s.startswith("- "):
                vias[s.split()[1]] = via_geometry(s)
            if section == "NETS":
                if s.startswith("- "):
                    net = s.split()[1]
                signal.extend((net, box) for box in plane_m5(s))
            if section != "SPECIALNETS":
                continue
            if s.startswith("- "):
                rail = s.split()[1]
            if rail not in {"VDD", "VSS"} or not s.startswith(("NEW met", "+ ROUTED met")):
                continue
            body = s.removeprefix("NEW ").removeprefix("+ ROUTED ")
            layer, width = body.split()[:2]
            if layer not in {"met2", "met3", "met4", "met5"}:
                continue
            xy = [tuple(map(int, c)) for c in COORD.findall(body)]
            if not xy:
                continue
            x, y = xy[0]
            if layer == "met5" and width == "1600" and len(xy) == 2 and xy[1][1] == y:
                u, _ = xy[1]
                for bank, (l, b, r, t) in banks.items():
                    if b <= y <= t and min(x, u) <= l and max(x, u) >= r:
                        assert (bank, rail, y) not in overlays
                        overlays[bank, rail, y] = no
            if layer == "met5":
                continue
            via = len(xy) == 1 and width == "0"
            pad = len(xy) == 2 and x == xy[1][0] and layer in {"met3", "met4"} and "DRCFILL" in body
            if not (via or pad):
                continue
            cy = y if via else (y + xy[1][1]) // 2
            for bank, (l, b, r, t) in banks.items():
                if not (l <= x <= r and b <= cy <= t):
                    continue
                key = (rail, x, cy)
                if via:
                    assert layer not in by_bank[bank][key], (bank, key, layer)
                    by_bank[bank][key][layer] = (no, body)
                else:
                    fill_by_bank[bank][key].append((no, body))
    assert len(banks) == 13, banks
    return banks, vias, overlays, by_bank, fill_by_bank, signal


def stack_boxes(key, stack, pads, vias):
    _, x, y = key
    via4, m4, m5 = vias[stack["met4"][1].split()[-1]]
    via3, m3, other_m4 = vias[stack["met3"][1].split()[-1]]
    via2, m2, other_m3 = vias[stack["met2"][1].split()[-1]]
    result = {"via4": via4, "via3": via3, "via2": via2, "met5": m5, "met2": m2,
              "met4": union_box(m4, other_m4), "met3": union_box(m3, other_m3)}
    for _, s in pads:
        (i, j), (u, v) = [tuple(map(int, c)) for c in COORD.findall(s)]
        layer, width = s.split()[:2]
        half = int(width) // 2
        shape = (min(i, u) - x - half, min(j, v) - y - half,
                 max(i, u) - x + half, max(j, v) - y + half)
        result[layer] = union_box(result[layer], shape)
    return result


def solve_row(keys, shapes, allowed, allow_residual=False):
    reach = max(max(shapes[k][layer][2] for k in keys) -
                min(shapes[k][layer][0] for k in keys) + lim for layer, lim in SPACING.items())
    prior = [[j for j in range(i) if key[1] - keys[j][1] <= reach]
             for i, key in enumerate(keys)]
    moved_shapes = {key: {dy: {layer: translate(shapes[key][layer], key[1], key[2] + dy)
                               for layer in SPACING}
                          for dy in offsets} for key, offsets in zip(keys, allowed)}
    states = {(): ((0, 0), ())}
    for i, key in enumerate(keys):
        frontier = {}
        pair_cost = {}
        for j in prior[i]:
            x_gap = key[1] - keys[j][1]
            levels = {layer: limit for layer, limit in SPACING.items()
                      if x_gap + shapes[key][layer][0] - shapes[keys[j]][layer][2] < limit}
            for other in {picks[j] for _, picks in states.values()}:
                for dy in allowed[i]:
                    a, b = moved_shapes[key][dy], moved_shapes[keys[j]][other]
                    failed = {layer for layer, limit in levels.items()
                              if distance_sq(a[layer], b[layer]) < limit ** 2}
                    pair_cost[j, other, dy] = (len(failed & {"met4", "via4"}),
                                               bool(failed - {"met4", "via4"}))
        for cost, picks in states.values():
            for dy in allowed[i]:
                penalties = [pair_cost[j, picks[j], dy] for j in prior[i]]
                residual = sum(cost for cost, _ in penalties)
                if any(blocked for _, blocked in penalties) or (residual and not allow_residual):
                    continue
                step = picks + (dy,)
                cost_here = (cost[0] + residual, cost[1] + abs(dy))
                recent = tuple(step[j] for j in prior[i + 1]) if i + 1 < len(keys) else ()
                if recent not in frontier or cost_here < frontier[recent][0]:
                    frontier[recent] = (cost_here, step)
        if not frontier:
            raise ValueError(f"No legal stagger at {key}, shifts={allowed[i]}")
        if len(frontier) > MAX_FRONTIER:
            frontier = dict(sorted(frontier.items(), key=lambda item: item[1][0])[:MAX_FRONTIER])
        states = frontier
    return next(iter(states.values()))


def repair_bank(bank, bbox, ports, vias, rows, stacks, pads, signals, obstacles, row_inserts, shifts):
    xl, yb, xr, yt = bbox
    pin = {net: sorted((xr - d, yb + a, xr - b, yb + c) for a, b, c, d in rs)
           for net, rs in ports.items()}
    pin_lefts = {net: [p[0] for p in rects] for net, rects in pin.items()}
    widest = {net: max(p[2] - p[0] for p in rects) for net, rects in pin.items()}

    def pin_range(net, left, right):
        return pin[net][bisect_left(pin_lefts[net], left - widest[net]):bisect_right(pin_lefts[net], right)]
    full = {key: val for key, val in stacks.items() if set(val) == {"met2", "met3", "met4"}}
    if len(full) != len(stacks) or set(pads) - set(full):
        raise ValueError(f"Unexpected fixed special shapes in {bank}: {len(stacks) - len(full)} partial stacks")
    contacts = []
    overlays = []
    rows_with_residual = []
    untouched_rows = []
    by_row = defaultdict(list)
    opposite = {"VDD": "VSS", "VSS": "VDD"}
    for key in full:
        rail, _, y = key
        row = min((r for n, r in rows if rail == n), key=lambda r: abs(y-r))
        assert abs(y - row) <= 100, (bank, key, row)
        by_row[rail, row].append(key)

    shapes = {key: stack_boxes(key, stack, pads.get(key, ()), vias) for key, stack in full.items()}
    signal_index = signal_obstacles(obstacles)
    for rail, row in sorted(by_row):
        keys = sorted(by_row[rail, row])
        row_low, row_high = row - 800, row + 800
        # The wide overlay runs only across this macro and remains on its old stripe.
        local_signal = [(net, box) for net, box in signals
                        if distance_sq((xl, row_low - 3400, xr, row_high + 3400), box) < 1605 ** 2]
        local_signal.extend(
            ("GDS met5", tuple(box)) for box in obstacles.get("met5", ())
            if distance_sq((xl, row_low - 4420, xr, row_high + 4420), box) < 1605 ** 2
        )
        allowed = []
        for key in keys:
            _, x, y = key
            original = [(a, b, c, d) for a, b, c, d in pin_range(rail, x, x)
                        if a <= x <= c and b <= y <= d]
            assert original, (bank, key)
            xs, ys, xe, ye = shapes[key]["met2"]
            m5_bottom, m5_top = shapes[key]["met5"][1::2]
            opposite_near = [
                p for p in pin_range(opposite[rail], x + xs - 140, x + xe + 140)
                if distance_sq((x + xs, y + ys - 4420, x + xe, y + ye + 4420), p) < 140 ** 2
            ]
            signal_near = {}
            for layer, spacing in SIGNAL_SPACING.items():
                a, b, c, d = translate(shapes[key][layer], x, y)
                movement = (a, b - 4420, c, d + 4420)
                nearby = set().union(*(signal_index.get((layer, bucket), ()) for bucket in buckets(movement, spacing)))
                signal_near[layer] = [box for box in nearby if distance_sq(movement, box) < spacing ** 2]
            choices = []
            for dy in dict.fromkeys((*OFFSETS, *FINE_OFFSETS)):
                lower = translate((xs, ys, xe, ye), x, y + dy)
                if dy and not any(b <= lower[1] and lower[3] <= d for _, b, _, d in original):
                    continue
                if any(distance_sq(lower, p) < 140 ** 2 for p in opposite_near):
                    continue
                if dy and any(
                    distance_sq(translate(shapes[key][layer], x, y + dy), box) < spacing ** 2
                    for layer, spacing in SIGNAL_SPACING.items() for box in signal_near[layer]
                ):
                    continue
                low = min(row_low, y + dy + m5_bottom)
                high = max(row_high, y + dy + m5_top)
                if dy and any(distance_sq((xl, low, xr, high), box) < 1605 ** 2 for _, box in local_signal):
                    continue
                choices.append(dy)
            assert choices, (bank, key)
            allowed.append(choices)
        coarse = [[dy for dy in choices if dy in OFFSETS] for choices in allowed]
        try:
            cost, picks = solve_row(keys, shapes, coarse)
        except ValueError:
            try:
                cost, picks = solve_row(keys, shapes, allowed, allow_residual=True)
            except ValueError as error:
                untouched_rows.append(dict(net=rail, source_y_dbu=row, detail=str(error)))
                contacts.extend((rail, x, y, 0) for _, x, y in keys)
                continue
        if cost[0]:
            rows_with_residual.append(dict(net=rail, source_y_dbu=row, predicted_pair_conflicts=cost[0]))
        low = min([row_low] + [k[2] + dy + shapes[k]["met5"][1] for k, dy in zip(keys, picks)])
        high = max([row_high] + [k[2] + dy + shapes[k]["met5"][3] for k, dy in zip(keys, picks)])
        low, high = 5 * (low // 5), 5 * math.ceil(high / 5)
        if (low + high) % 10:
            high += 5
        gaps = {net: math.sqrt(distance_sq((xl, low, xr, high), box))
                for net, box in local_signal}
        assert all(distance_sq((xl, low, xr, high), box) >= min(1600 ** 2,
                   distance_sq((xl, row_low, xr, row_high), box)) for _, box in local_signal), (bank, rail, row, gaps)
        if high - low > 1600:
            middle = (low + high) // 2
            path = f"      NEW met5 {high-low} + SHAPE STRIPE ( {xl} {middle} ) ( {xr} {middle} )\n"
            row_inserts[rows[rail, row]].append(path)
            overlays.append(dict(net=rail, source_y_dbu=row, low_dbu=low, high_dbu=high, signal_gaps_dbu=gaps))
        for key, dy in zip(keys, picks):
            _, x, y = key
            contacts.append((rail, x, y, dy))
            if dy:
                for no, _ in (*full[key].values(), *pads.get(key, ())):
                    assert no not in shifts
                    shifts[no] = dy
    return dict(name=bank, bbox_dbu=bbox, stripe_count=len(rows), occupied_stripes=len(by_row),
                overlays=overlays, contacts=contacts, rows_with_residual=rows_with_residual, untouched_rows=untouched_rows,
                shift_histogram_dbu=dict(sorted(Counter(dy for _, _, _, dy in contacts).items())))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("lef", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--signal-obstacles", type=Path)
    args = parser.parse_args()
    w, h, ports = lef_ports(args.lef)
    banks, vias, overlays, stacks, pads, signal = load_def(args.source, w, h)
    obstacles = json.loads(args.signal_obstacles.read_text()) if args.signal_obstacles else {}
    print(f"Found {len(banks)} SRAMs and {len(signal)} M5 signal shapes", flush=True)
    row_inserts, shifts = defaultdict(list), {}
    results = []
    problems = []
    for bank, bbox in banks.items():
        rows = {(net, y): no for (name, net, y), no in overlays.items() if name == bank}
        try:
            result = repair_bank(bank, bbox, ports, vias, rows, stacks[bank], pads[bank], signal,
                                 obstacles.get(bank, {}), row_inserts, shifts)
        except ValueError as error:
            print(f"{bank}: {error}", flush=True)
            problems.append(bank)
            continue
        results.append(result)
        print(f"{bank}: {len(result['contacts'])} contacts, {len(rows)} stripes, "
              f"{len(result['overlays'])} overlays, {len(result['rows_with_residual'])} residual rows, "
              f"{len(result['untouched_rows'])} blocked rows, "
              f"{len(result['contacts']) - result['shift_histogram_dbu'].get(0, 0)} moved", flush=True)
    if problems:
        raise RuntimeError(f"{len(problems)} banks without a verified placement")
    args.output.mkdir(exist_ok=True)
    with args.source.open(encoding="ascii") as inp, (args.output / "soc-pdn.def").open("w", encoding="ascii", newline="\n") as out:
        for no, line in enumerate(inp):
            if no in shifts:
                dy = shifts[no]
                line = COORD.sub(lambda m: f"( {m[1]} {int(m[2]) + dy} )", line)
            out.write(line)
            out.writelines(row_inserts.get(no, ()))
    metadata = dict(banks=results, explicit_m5_signal_shapes=len(signal), shifted_def_records=len(shifts),
                    inserted_met5_overlays=sum(map(len, row_inserts.values())),
                    actual_gds_signals_protected=bool(obstacles))
    (args.output / "geometry.json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="ascii")


if __name__ == "__main__":
    main()
