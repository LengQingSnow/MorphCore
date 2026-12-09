"""Build a bank-5 power-grid test window from the routed E1 DEF."""

from collections import defaultdict
import json
from pathlib import Path
import re
import sys

src, lef, out = map(Path, sys.argv[1:])
bank_name = r"memory.g_bank\[5\].u_mem"
macro = "sram22_256x32m4w8"
die_box = (1380000, 735000, 1681640, 1167880)
bank_box = (1385000, 740000, 1676640, 1162880)
test_rows = {"VDD": (962880, 990080), "VSS": (976480, 1003680)}
width = 1600
stagger_y = 2720
left, right = 1386000, 1401000
route_x = {"VDD": (left, 1398000), "VSS": (1388800, right)}
coords = re.compile(r"\( (-?\d+) (-?\d+) \)")
via_definitions = []
contacts = defaultdict(list)
stacks = defaultdict(list)
old_stripes = set()
section = None
with src.open() as f:
    for line in f:
        s = line.strip()
        if s.startswith("VIAS "):
            section = "vias"
        elif s == "END VIAS":
            via_definitions.append(line)
            section = None
        elif s.startswith("SPECIALNETS "):
            section = "special"
        elif s == "END SPECIALNETS":
            break
        if section == "vias":
            via_definitions.append(line)
        if section != "special":
            continue
        if s.startswith("- "):
            rail = s.split()[1]
        xy = [tuple(map(int, p)) for p in coords.findall(s)]
        if not xy or not s.startswith(("NEW met", "+ ROUTED met")):
            continue
        s = s.removeprefix("+ ROUTED ").removeprefix("NEW ")
        x, y = xy[0]
        if s.startswith("met5 1600 + SHAPE STRIPE") and y in test_rows[rail]:
            if len(xy) == 2 and x <= bank_box[0] and xy[1][0] >= bank_box[2] and y == xy[1][1]:
                old_stripes.add((rail, y))
        if not 1389500 <= x <= 1398000:
            continue
        if len(xy) == 1 and y in test_rows[rail] and s.startswith(("met2 0 ", "met3 0 ", "met4 0 ")):
            contacts[(rail, x, y)].append(s)
        elif len(xy) == 2 and s.startswith(("met3 ", "met4 ")) and "DRCFILL" in s:
            x2, y2 = xy[1]
            if x == x2 and (y + y2) % 2 == 0 and (y + y2) // 2 in test_rows[rail]:
                stacks[(rail, x, (y+y2)//2)].append(s)

assert len(contacts) == 18 and old_stripes == {(n,y) for n,ys in test_rows.items() for y in ys}
assert set(stacks) == set(contacts)
assert all(len(v) == 3 for v in contacts.values())
assert all(len(v) == 2 for v in stacks.values())

pin_rects = {}
current = None
for line in lef.read_text().splitlines():
    words = line.split()
    if not words:
        continue
    if words[0] == "PIN":
        current = words[1] if words[1] in {"vdd", "vss"} else None
    if not current:
        continue
    if words[:2] == ["END", current]:
        current = None
    if words[0] == "LAYER":
        metal = words[1].strip(";")
    if words[0] == "RECT" and metal == "met2":
        a, b, c, d = (round(1000 * float(x)) for x in words[1:5])
        # LEF local coordinates mapped through the DEF W orientation.
        box = (bank_box[2]-d, bank_box[1]+a, bank_box[2]-b, bank_box[1]+c)
        pin_rects.setdefault(current.upper(), []).append(box)


def overlaps_m2_port(rail, x, y):
    return [i for i,(a,b,c,d) in enumerate(pin_rects[rail])
            if a <= x <= c and b <= y <= d]


def relocate(coords_match, shift):
    return f"( {coords_match[1]} {int(coords_match[2])+shift} )"


def metal5(w, x, y, u, v):
    return f"met5 {w} + SHAPE STRIPE ( {x} {y} ) ( {u} {v} )"


def biterms(pins):
    return "".join(f"    - {key} + NET {key} + SPECIAL + DIRECTION INOUT + USE {kind}\n"
                   f"      + PORT + LAYER met5 ( -800 -800 ) ( 800 800 )\n"
                   f"      + FIXED ( {x} {y} ) N ;\n"
                   for key, (kind, x, y) in pins.items())


for variant in ("original", "stagger", "reduced"):
    rails = {}
    ports = {}
    manifest = []
    for rail, y_values in test_rows.items():
        routes = []
        x_bar = left if rail == "VDD" else right
        y0, y1 = y_values[0]-1400, y_values[-1]+4200
        routes.append(metal5(width,x_bar,y0,x_bar,y1))
        ports[rail] = ("POWER" if rail == "VDD" else "GROUND",x_bar,y_values[0])
        for ri,y in enumerate(y_values):
            xs = sorted(x for key,x,row_y in contacts if key==rail and row_y==y)
            assert len(xs) == (5 if rail=="VDD" else 4)
            rail_w = width + stagger_y if variant=="stagger" else width
            rail_y = y + stagger_y//2 if variant=="stagger" else y
            a,b = route_x[rail]
            routes.append(metal5(rail_w,a,rail_y,b,rail_y))
            for i,x in enumerate(xs):
                if variant=="reduced" and i%2 != ri:
                    continue
                shift = stagger_y if variant=="stagger" and i%2 else 0
                key=(rail,x,y)
                landing = overlaps_m2_port(rail,x,y+shift)
                original = overlaps_m2_port(rail,x,y)
                if not landing or not original or not set(original).intersection(landing):
                    raise ValueError(f"Missing continuous macro rail at {variant} {rail} {x} {y+shift}")
                for line in stacks[key]+contacts[key]:
                    routes.append(coords.sub(lambda m: relocate(m,shift),line))
                manifest.append({"net":rail,"x_dbu":x,"y_dbu":y+shift,"original_y_dbu":y,
                                 "macro_lef_pin_rects":landing})
        rails[rail] = routes
    for rail in test_rows:
        original_x = {x for n,x,_ in contacts if n == rail}
        assert {o["x_dbu"] for o in manifest if o["net"] == rail} == original_x
    vp = out/variant
    vp.mkdir()
    with (vp/"probe.def").open("w") as f:
        f.write("VERSION 5.8 ;\nDIVIDERCHAR \"/\" ;\nBUSBITCHARS \"[]\" ;\n")
        f.write(f"DESIGN sram_pdn_probe ;\nUNITS DISTANCE MICRONS 1000 ;\n"
                f"DIEAREA ( {die_box[0]} {die_box[1]} ) ( {die_box[2]} {die_box[3]} ) ;\n")
        f.writelines(via_definitions)
        f.write(f"COMPONENTS 1 ;\n    - {bank_name} {macro} + FIXED ( {bank_box[0]} {bank_box[1]} ) W ;\nEND COMPONENTS\n")
        f.write("PINS 2 ;\n"+biterms(ports)+"END PINS\nSPECIALNETS 2 ;\n")
        for rail, paths in rails.items():
            kind=ports[rail][0]
            f.write(f"    - {rail} ( PIN {rail} ) ( {bank_name} {rail.lower()} ) + USE {kind}\n")
            f.write("      + ROUTED "+paths[0]+"\n")
            f.writelines("      NEW "+path+"\n" for path in paths[1:])
            f.write("    ;\n")
        f.write("END SPECIALNETS\nNETS 0 ;\nEND NETS\nEND DESIGN\n")
    (vp/"contacts.json").write_text(json.dumps(manifest,indent=2)+"\n")
    print(variant, "VDD", sum(o["net"]=="VDD" for o in manifest),
          "VSS", sum(o["net"]=="VSS" for o in manifest), "source met5 width DBU",width,flush=True)
