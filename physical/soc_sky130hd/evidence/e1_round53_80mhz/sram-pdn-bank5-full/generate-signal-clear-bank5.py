"""Reconstruct every bank-5 PDN stack and seek legal displaced contact positions."""

from collections import Counter, defaultdict
import json
import math
from pathlib import Path
import re
import sys

source, lef, output = map(Path, sys.argv[1:4])
pin_aware = "--pin-aware" in sys.argv[4:]
keep_m5_signal = "--keep-m5-signal" in sys.argv[4:]
enclosure_aware = "--enclosure-aware" in sys.argv[4:] or keep_m5_signal
macro_name = r"memory.g_bank\[5\].u_mem"
macro_type = "sram22_256x32m4w8"
xl, yb, xr, yt = 1385000, 740000, 1676640, 1162880
coord = re.compile(r"\( (-?\d+) (-?\d+) \)")
via_commands = []
via_shapes = {}
landings = defaultdict(dict)
pads = defaultdict(list)
rows = defaultdict(set)


def via_parameters(text, name, count):
    match = re.search(rf"\+ {name} ((?:-?\d+\s+){{{count}}})", text)
    return tuple(map(int, match[1].split())) if match else None


def via_geometry(text):
    cut = via_parameters(text, "CUTSIZE", 2)
    if not cut:
        return None
    sx, sy = (via_parameters(text, "CUTSPACING", 2) or (0, 0))
    nr, nc = via_parameters(text, "ROWCOL", 2) or (1, 1)
    x, y = (via_parameters(text, "ORIGIN", 2) or (0, 0))
    offsets = via_parameters(text, "OFFSET", 4) or (0,0,0,0)
    enc = via_parameters(text, "ENCLOSURE", 4)
    w = cut[0] * nc + sx * (nc - 1)
    h = cut[1] * nr + sy * (nr - 1)
    if w%2 or h%2:
        raise ValueError(f"Unsupported fractional via centers {text}")
    cut_box = (x-w//2, y-h//2, x+w//2, y+h//2)
    enclosures = tuple((cut_box[0]-ex+ox, cut_box[1]-ey+oy, cut_box[2]+ex+ox, cut_box[3]+ey+oy)
                       for ex,ey,ox,oy in zip(enc[::2],enc[1::2],offsets[::2],offsets[1::2]))
    return (cut_box, *enclosures)


section = None
with source.open() as f:
    for line in f:
        s = line.strip()
        if s.startswith("VIAS "):
            section = "vias"
        elif s == "END VIAS":
            via_commands.append(line)
            section = None
        elif s.startswith("SPECIALNETS "):
            section = "special"
        elif s == "END SPECIALNETS":
            break
        if section == "vias":
            via_commands.append(line)
            if s.startswith("- "):
                via_shapes[s.split()[1]] = via_geometry(s)
        if section != "special":
            continue
        if s.startswith("- "):
            rail = s.split()[1]
        xy = [tuple(map(int, c)) for c in coord.findall(s)]
        if not xy or not s.startswith(("NEW met", "+ ROUTED met")):
            continue
        s = s.removeprefix("+ ROUTED ").removeprefix("NEW ")
        layer, width = s.split()[:2]
        x, y = xy[0]
        if layer == "met5" and len(xy) == 2 and yb <= y <= yt:
            if width == "1600" and xy[1][1] == y and x <= xl and xy[1][0] >= xr:
                rows[rail].add(y)
        if not (xl <= x <= xr and yb-1000 <= y <= yt+1000):
            continue
        if len(xy) == 1 and yb <= y <= yt and width == "0" and layer in ("met2","met3","met4"):
            key = (rail,x,y)
            assert layer not in landings[key]
            landings[key][layer] = s
        elif len(xy) == 2 and layer in ("met3","met4") and "DRCFILL" in s:
            u, v = xy[1]
            if x == u and yb <= (y+v)//2 <= yt:
                pads[rail,x,(y+v)//2].append(s)

assert len(landings) == 2226, len(landings)
assert Counter(k[0] for k in landings) == {"VDD":1121,"VSS":1105}
off_stack_pads = {key: val for key,val in pads.items() if key not in landings}
assert not off_stack_pads, list(off_stack_pads)[:6]
assert all(len(v) == 3 for v in landings.values())
assert [len(rows[r]) for r in ("VDD","VSS")] == [16,15]

rectangles = defaultdict(list)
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
        layer = words[1].strip(";")
    if words[0] == "RECT" and layer == "met2":
        a,b,c,d = (round(float(v)*1000) for v in words[1:5])
        rectangles[current.upper()].append((xr-d,yb+a,xr-b,yb+c))


def port_geometry(key):
    rail,x,y=key
    return [(a,b,c,d) for a,b,c,d in rectangles[rail] if a <= x <= c and b <= y <= d]


def union_box(shape, other):
    return (min(shape[0],other[0]),min(shape[1],other[1]),
            max(shape[2],other[2]),max(shape[3],other[3]))


def stack_boxes(key):
    _, x, y = key
    a = via_shapes[landings[key]["met4"].split()[-1]]
    b = via_shapes[landings[key]["met3"].split()[-1]]
    c = via_shapes[landings[key]["met2"].split()[-1]]
    assert a and b and c
    via4_cut, upper_pad, met5 = a
    via3_cut, middle_pad, via3_met4 = b
    via2_cut, met2, via2_met3 = c
    boxes = {"via4":via4_cut,"via3":via3_cut,"via2":via2_cut,
             "met4":union_box(upper_pad,via3_met4),"met3":union_box(middle_pad,via2_met3),
             "met2":met2,"met5":met5}
    for s in pads[key]:
        layer,w = s.split()[:2]
        (i,j),(u,v) = [tuple(map(int,pos)) for pos in coord.findall(s)]
        half=int(w)//2
        box = (min(i,u)-x-half,min(j,v)-y,max(i,u)-x+half,max(j,v)-y)
        boxes[layer]=union_box(boxes[layer],box)
    return boxes


shapes={key:stack_boxes(key) for key in landings}
by_row=defaultdict(list)
for key in landings:
    row=min(rows[key[0]],key=lambda k:abs(key[2]-k))
    assert abs(key[2]-row)<=40
    by_row[key[0],row].append(key)

spacing={"met4":300,"met3":300,"via4":800,"via3":200,"via2":200}
x_range=max(max(s[layer][2] for s in shapes.values())
            - min(s[layer][0] for s in shapes.values()) + limit
            for layer,limit in spacing.items())


def clears_opposite_pin(key, dy):
    rail,x,y=key
    i,j,k,l=shapes[key]["met2"]
    opposite="VSS" if rail=="VDD" else "VDD"
    for a,b,c,d in rectangles[opposite]:
        dx=max(0,x+i-c,a-x-k)
        gap=max(0,y+dy+j-d,b-y-dy-l)
        if dx*dx+gap*gap < 140*140:
            return False
    return True


def legal_pair(first, dy_first, second, dy_second):
    _,x,y=first
    _,a,b=second
    for layer, lim in spacing.items():
        i,j,k,l=shapes[first][layer]
        u,v,w,z=shapes[second][layer]
        dx=max(0,x+i-a-w,a+u-x-k)
        dy=max(0,y+dy_first+j-b-dy_second-z,b+dy_second+v-y-dy_first-l)
        if dx*dx+dy*dy < lim*lim:
            return False
    return True


assign={}
for (rail,row), points in sorted(by_row.items()):
    keys=sorted(points)
    prior = []
    allowed = []
    for i,k in enumerate(keys):
        original=port_geometry(k)
        if not original:
            raise ValueError(f"Original contact outside SRAM pin center: {k}")
        order=(0,2720,-2720,2040,-2040,3400,-3400)
        offset_list=[dy for dy in order if any(b<=k[2]+dy<=d for _,b,_,d in original)
                     and (not (pin_aware or enclosure_aware) or clears_opposite_pin(k,dy))]
        if enclosure_aware:
            low,high=shapes[k]["met2"][1::2]
            offset_list=[dy for dy in offset_list if dy==0 or
                         any(b<=k[2]+dy+low and k[2]+dy+high<=d for _,b,_,d in original)]
        if keep_m5_signal and rail=="VSS" and row==813280:
            # Archived net12786 crosses the bank at y=817.700 um. Reserve its
            # nominal half-width and the deck spacing plus one mask-grid margin.
            ceiling = 817700 - 800 - 1600 - 5
            offset_list=[dy for dy in offset_list if k[2]+dy+shapes[k]["met5"][3]<=ceiling]
        allowed.append(offset_list)
        prior.append([j for j in range(i) if k[1]-keys[j][1] <= x_range])
    reachable = {(): ()}
    for i,k in enumerate(keys):
        history_ids=prior[i]
        # Keep only choices for contacts close enough to affect this point.
        next_frontier={}
        for picks in reachable.values():
            for dy in allowed[i]:
                if any(not legal_pair(keys[j],picks[j],k,dy) for j in history_ids):
                    continue
                step=picks+(dy,)
                recent=tuple(step[j] for j in prior[i+1]) if i+1<len(keys) else ()
                current=next_frontier.get(recent)
                if current is None or sum(abs(c) for c in step) < sum(abs(c) for c in current):
                    next_frontier[recent]=step
        if not next_frontier:
            raise ValueError(f"No legal stagger arrangement in {rail} row {row} at {k}; tries {allowed[i]}")
        reachable=next_frontier
    best=min(reachable.values(),key=lambda s: (sum(abs(v) for v in s),max(s)-min(s)))
    assign.update(zip(keys,best))


def metal5(w, x, y, u, v):
    return f"met5 {w} + SHAPE STRIPE ( {x} {y} ) ( {u} {v} )"


def relocated(match, dy):
    return f"( {match[1]} {int(match[2])+dy} )"


def rail_paths(rail, offsets):
    lbar, rbar = xl-8000, xr+8000
    bar=lbar if rail=="VDD" else rbar
    prefix=metal5(1600,bar,min(rows[rail])-4200,bar,max(rows[rail])+4200)
    x0,x1=(bar,xr+1800) if rail=="VDD" else (xl-1800,bar)
    paths=[prefix]
    records=[]
    widths=[]
    for row in sorted(rows[rail]):
        points=sorted(by_row[rail,row])
        low=min([row-800]+[k[2]+offsets[k]+shapes[k]["met5"][1] for k in points])
        high=max([row+800]+[k[2]+offsets[k]+shapes[k]["met5"][3] for k in points])
        if offsets is assign:
            low=5*(low//5)
            high=5*math.ceil(high/5)
        else:
            assert low == row-800 and high == row+800
        # Set integer DEF midpoints exactly using an even DBU width.
        if (high-low)%2:
            high+=5
        if (high+low)%10:
            high+=10
        w=high-low
        paths.append(metal5(w,x0,(high+low)//2,x1,(high+low)//2))
        widths.append({"net":rail,"source_y_dbu":row,"width_dbu":w,"low_dbu":low,"high_dbu":high})
        for key in points:
            shift=offsets[key]
            for text in pads[key] + list(landings[key].values()):
                paths.append(coord.sub(lambda m: relocated(m,shift),text))
            records.append({"net":rail,"x_dbu":key[1],"y_dbu":key[2]+shift,"original_y_dbu":key[2]})
    return paths, (bar,min(rows[rail])), records, widths


variants=(("stagger_signal_clear",assign),) if keep_m5_signal else (("stagger_enclosure",assign),) if enclosure_aware else (
    (("stagger_pinaware",assign),) if pin_aware else (("original",dict.fromkeys(landings,0)),("stagger",assign))
)
for name, offsets in variants:
    dest=output/name
    dest.mkdir()
    data={rail:rail_paths(rail,offsets) for rail in ("VDD","VSS")}
    with (dest/"bank5.def").open("w") as f:
        f.write("VERSION 5.8 ;\nDIVIDERCHAR \"/\" ;\nBUSBITCHARS \"[]\" ;\n")
        f.write(f"DESIGN sram_bank5_pdn ;\nUNITS DISTANCE MICRONS 1000 ;\n"
                f"DIEAREA ( {xl-12000} {yb-8000} ) ( {xr+12000} {yt+8000} ) ;\n")
        f.writelines(via_commands)
        f.write(f"COMPONENTS 1 ;\n    - {macro_name} {macro_type} + FIXED ( {xl} {yb} ) W ;\nEND COMPONENTS\n")
        f.write("PINS 2 ;\n")
        for rail, kind in (("VDD","POWER"),("VSS","GROUND")):
            x,y=data[rail][1]
            f.write(f"    - {rail} + NET {rail} + SPECIAL + DIRECTION INOUT + USE {kind}\n"
                    f"      + PORT + LAYER met5 ( -800 -800 ) ( 800 800 )\n      + FIXED ( {x} {y} ) N ;\n")
        f.write("END PINS\nSPECIALNETS 2 ;\n")
        for rail, kind in (("VDD","POWER"),("VSS","GROUND")):
            routes=data[rail][0]
            f.write(f"    - {rail} ( PIN {rail} ) ( {macro_name} {rail.lower()} ) + USE {kind}\n")
            f.write("      + ROUTED "+routes[0]+"\n")
            f.writelines("      NEW "+path+"\n" for path in routes[1:])
            f.write("    ;\n")
        f.write("END SPECIALNETS\nNETS 0 ;\nEND NETS\nEND DESIGN\n")
    points=[c for val in data.values() for c in val[2]]
    widths=[c for val in data.values() for c in val[3]]
    metadata={"contacts":points,"stripes":widths,
              "source_xy_dbu":{key:data[key][1] for key in data},
              "shift_histogram_dbu":dict(sorted(Counter(offsets.values()).items()))}
    (dest/"geometry.json").write_text(json.dumps(metadata,indent=2)+"\n")
    print(name,"contacts",len(points),"stripes",len(widths),"shift histogram",metadata["shift_histogram_dbu"],
          "met5 width range",min(r["width_dbu"] for r in widths),max(r["width_dbu"] for r in widths),flush=True)
