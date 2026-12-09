"""Resolve southern SRAM row spacing while keeping the lower two via layers fixed."""

import argparse
from collections import Counter
from dataclasses import dataclass
import json
from pathlib import Path
import re
import runpy
from xml.etree.ElementTree import parse


ROW = 242080
WIDTH = 400
COORD = re.compile(r"\( (-?\d+) (-?\d+) \)")
FILL = re.compile(r"^(\s*NEW met4 )(\d+)( \+ SHAPE DRCFILL )")
VIA = re.compile(r"^\s*NEW met4 0 \+ SHAPE STRIPE \( (-?\d+) (-?\d+) \) (via5_6_\S+)")
MARK_POINT = re.compile(r"(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)")


@dataclass(frozen=True)
class Placement:
    shift: int
    strip: tuple
    top: tuple
    cut: tuple
    original: bool


def gap_sq(a, b):
    x = max(0, a[0] - b[2], b[0] - a[2])
    y = max(0, a[1] - b[3], b[1] - a[3])
    return x*x + y*y


def put(box, x, y):
    return tuple(v + (x if i % 2 == 0 else y) for i, v in enumerate(box))


def pair_conflicts(a, b, low_a, low_b):
    m4 = any(gap_sq(x, y) < 305**2 for x in (low_a, a.top, a.strip)
             for y in (low_b, b.top, b.strip))
    via = gap_sq(a.cut, b.cut) < 805**2
    return int(m4) + int(via)


def solve(choices, fixed):
    previous = [
        [j for j in range(i) if min(c.top[0] for c in choices[i]) -
         max(c.top[2] for c in choices[j]) < 810]
        for i in range(len(choices))
    ]
    states = {(): ((0, 0, 0), ())}
    for i, options in enumerate(choices):
        frontier = {}
        pairs = {(j, a, b): pair_conflicts(choices[j][a], option, fixed[j], fixed[i])
                 for j in previous[i] for a in {p[j] for _, p in states.values()}
                 for b, option in enumerate(options)}
        for cost, path in states.values():
            for k, option in enumerate(options):
                residual = sum(pairs[j, path[j], k] for j in previous[i])
                updated = (cost[0] + residual, cost[1] + abs(option.shift), cost[2] + int(not option.original))
                steps = path + (k,)
                key = tuple(steps[j] for j in previous[i + 1]) if i + 1 < len(choices) else ()
                if key not in frontier or updated < frontier[key][0]:
                    frontier[key] = updated, steps
        states = dict(sorted(frontier.items(), key=lambda item: item[1][0])[:128])
    return min(states.values())


def read_candidate(path, expected):
    records = {key: {} for key in expected}
    with path.open(encoding="ascii") as f:
        special = vss = False
        for no, line in enumerate(f, 1):
            s = line.strip()
            if s.startswith("SPECIALNETS "):
                special = True
            if s == "END SPECIALNETS":
                break
            if not special:
                continue
            if s.startswith("- "):
                vss = s.split()[1] == "VSS"
            if not vss:
                continue
            if match := VIA.match(line):
                x, y = map(int, match.groups()[:2])
                if (x, y) in records:
                    assert "via" not in records[x, y]
                    records[x, y]["via"] = no, line, match[3]
            if match := FILL.match(line):
                (a,b),(c,d) = [tuple(map(int, p)) for p in COORD.findall(line)]
                site = (a, (b+d)//2)
                if a == c and site in records:
                    assert "fill" not in records[site]
                    records[site]["fill"] = no, line, (a-int(match[2])//2, min(b,d), a+int(match[2])//2, max(b,d))
    assert all("via" in site for site in records.values())
    return records


def marker_rows(path, bounds):
    result = {number: [] for number in bounds}
    root = parse(path)
    assert root.findtext("top-cell") == "morphcore_soc"
    for mark in root.findall("items/item"):
        rule = mark.findtext("category").strip("'")
        if rule not in {"m4.2", "via4.2"} or mark.findtext("cell") != "morphcore_soc":
            continue
        value = mark.findtext("values/value")
        points = [(round(float(x)*1000), round(float(y)*1000)) for x,y in MARK_POINT.findall(value)]
        cx, cy = (sum(a)/len(a) for a in zip(*points))
        for number, (left, right) in bounds.items():
            if left <= cx <= right and abs(cy-ROW) <= 5000:
                result[number].append((rule, value, points))
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("source", type=Path)
    p.add_argument("original", type=Path)
    p.add_argument("lef", type=Path)
    p.add_argument("plan", type=Path)
    p.add_argument("markers", type=Path)
    p.add_argument("obstacles", type=Path)
    p.add_argument("geometry_code", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--banks", nargs="+", type=int, default=[2])
    a = p.parse_args()
    g = runpy.run_path(str(a.geometry_code))
    w,h,_ = g["lef_ports"](a.lef)
    _,via_defs,_,stacks,_,_ = g["load_def"](a.original,w,h)
    banks = {b["name"]:b for b in json.loads(a.plan.read_text())["banks"]}
    obstacles = json.loads(a.obstacles.read_text())
    selected = {n: banks[rf"memory.g_bank\[{n}\].u_mem"] for n in a.banks}
    bounds = {n: (b["bbox_dbu"][0], b["bbox_dbu"][2]) for n,b in selected.items()}
    marks = marker_rows(a.markers, bounds)
    row_sites = {n: sorted((x,y+dy,y) for rail,x,y,dy in bank["contacts"] if rail=="VSS" and abs(y-ROW)<=100)
                 for n,bank in selected.items()}
    records = read_candidate(a.source, {(x,y) for sites in row_sites.values() for x,y,_ in sites})
    changes = {}
    row_data = []
    for number,bank in selected.items():
        name=bank["name"]
        sites=row_sites[number]
        stripe=next(s for s in bank["overlays"] if s["net"]=="VSS" and s["source_y_dbu"]==ROW)
        fixed=[]
        all_choices=[]
        before={}
        for x,y,orig_y in sites:
            old=stacks[name]["VSS",x,orig_y]
            record=records[x,y]
            top_name=record["via"][2]
            assert top_name==old["met4"][1].split()[-1]
            via4,top_pad,met5=via_defs[top_name]
            _,_,low_pad=via_defs[old["met3"][1].split()[-1]]
            lower=put(low_pad,x,y)
            actual_top=put(top_pad,x,y)
            original=Placement(0,record["fill"][2] if "fill" in record else actual_top,
                               actual_top,put(via4,x,y),True)
            before[x,y]=original
            fixed.append(lower)
            if "fill" not in record:
                all_choices.append([original])
                continue
            m4_block=[q for q in obstacles[name]["met4"]
                      if gap_sq((x-700,y-5000,x+700,y+5000),q)<305**2]
            cut_block=[q for q in obstacles[name]["via4"]
                       if gap_sq((x-400,y-5000,x+400,y+5000),q)<805**2]
            options=[original]
            for delta in (0,*(v for step in range(170,4081,170) for v in (step,-step))):
                ny=y+delta
                if not (stripe["low_dbu"]<=ny+met5[1] and ny+met5[3]<=stripe["high_dbu"]):
                    continue
                if delta:
                    lo,hi=min(y,ny)-330,max(y,ny)+330
                else:
                    lo,hi=original.strip[1],original.strip[3]
                strip=(x-WIDTH//2,lo,x+WIDTH//2,hi)
                top,cut=put(top_pad,x,ny),put(via4,x,ny)
                if any(gap_sq(s,q)<305**2 for s in (strip,top) for q in m4_block):
                    continue
                if any(gap_sq(cut,q)<805**2 for q in cut_block):
                    continue
                options.append(Placement(delta,strip,top,cut,False))
            all_choices.append(options)
        cost,chosen=solve(all_choices,fixed)
        if cost[0]:
            print(f"bank {number}: {cost[0]} predicted spacing pairs remain",flush=True)
        source_classes=Counter()
        for rule,value,points in marks[number]:
            if rule!="m4.2":
                continue
            source_names=[]
            pieces=re.findall(r"\(([^)]*)\)",value)
            if len(pieces)!=2:
                source_classes["other marker shape"]+=1
                continue
            for edge in pieces:
                xy=[(float(x)*1000,float(y)*1000) for x,y in MARK_POINT.findall(edge)]
                x,y=(sum(axis)/len(axis) for axis in zip(*xy))
                tags=set()
                for i,(xx,yy,_) in enumerate(sites):
                    q=before[xx,yy]
                    for tag,r in (("DRCFILL",q.strip),("via4 pad",q.top),("via3 pad",fixed[i])):
                        ll,bb,rr,tt=r
                        if ll-1<=x<=rr+1 and bb-1<=y<=tt+1:
                            tags.add(tag)
                source_names.append("+".join(sorted(tags)) or "other met4")
            source_classes[" / ".join(sorted(source_names))]+=1
        deltas=[]
        revised=0
        for (x,y,_),options,index in zip(sites,all_choices,chosen):
            option=options[index]
            if option.original:
                continue
            record=records[x,y]
            no,line,_=record["fill"]
            _,lo,_,hi=option.strip
            fill=f"      NEW met4 {WIDTH} + SHAPE DRCFILL ( {x} {lo} ) ( {x} {hi} )\n"
            changes[no]={"before":line,"after":fill,"kind":"met4_bridge","bank":number}
            revised+=1
            if option.shift:
                no,line,_=record["via"]
                updated=COORD.sub(f"( {x} {y+option.shift} )",line,count=1)
                changes[no]={"before":line,"after":updated,"kind":"via4_center","bank":number}
                deltas.append([x,y,y+option.shift])
        row_data.append(dict(number=number,name=name,x_range_dbu=bounds[number],contacts=len(sites),
                             stripe_y_extent_dbu=[stripe["low_dbu"],stripe["high_dbu"]],
                             markers_before=Counter(rule for rule,_,_ in marks[number]),m4_classes=source_classes,
                             narrowed_or_extended_m4=revised,moved_via4=len(deltas),
                             model_residual_pairs=cost[0],via4_moves=deltas))
        print({k:v for k,v in row_data[-1].items() if k!="via4_moves"},flush=True)
    assert changes
    a.output.mkdir()
    with a.source.open(encoding="ascii") as inp, (a.output/"soc-pdn.def").open("w",encoding="ascii",newline="\n") as out:
        for no,line in enumerate(inp,1):
            out.write(changes[no]["after"] if no in changes else line)
    result=dict(row_y_dbu=ROW,banks=row_data,changes=[dict(def_line=k,**v) for k,v in sorted(changes.items())])
    (a.output/"patch-changes.json").write_text(json.dumps(result,indent=2)+"\n")


if __name__=="__main__":
    main()
