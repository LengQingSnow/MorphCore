"""Check scope, continuity, and DRC after a local physical edit."""
import hashlib
import re
import sys
from collections import Counter
from pathlib import Path

root, folder = map(Path, sys.argv[1:3])
sys.path.insert(0, str(root))
from route_marker_io import load_report
variant = sys.argv[3]

def read_def(path, net):
    digest = hashlib.sha256()
    routes = {}
    inside = False
    found = set()
    with path.open("rb") as src:
        for row in src:
            for name in net:
                if row.lstrip().startswith(f"- {name} ".encode()):
                    inside = True
                    found.add(name)
                    active = name
                    break
            if inside:
                routes.setdefault(active,[]).append(row.decode("ascii").strip())
                if b";" in row:
                    inside = False
            else:
                digest.update(row)
    assert found == set(net) and not inside, path
    return digest.hexdigest(), routes

def route_graph(rows):
    segments=[]; vias=set(); terminals=set()
    parents={}
    via_map = {}
    def parent(a):
        parents.setdefault(a,a)
        while a!=parents[a]:
            parents[a]=parents[parents[a]]
            a=parents[a]
        return a
    def join(a,b):
        parents[parent(a)]=parent(b)
    def touches(point,a,b):
        return (min(a[0],b[0]) <= point[0] <= max(a[0],b[0]) and
                min(a[1],b[1]) <= point[1] <= max(a[1],b[1]))
    for line in rows:
        if not line.startswith(("+ ROUTED ", "NEW ")):
            continue
        layer,raw=re.match(r"(?:\+ ROUTED|NEW) (\w+) (.*)",line).groups()
        raw=raw.rstrip(" ;")
        x=y=None
        points=[]
        while raw.startswith("("):
            m=re.match(r"\(\s*(\d+|\*)\s+(\d+|\*)(?:\s+\d+)?\s*\)\s*",raw)
            a,b=m.groups()
            x=x if a=="*" else int(a)
            y=y if b=="*" else int(b)
            points.append((x,y))
            raw=raw[m.end():]
        if not raw:
            assert len(points)==2
            a,b=points
            assert a[0]==b[0] or a[1]==b[1]
            segments.append((layer,a,b))
            join((layer,a),(layer,b))
        elif not raw.startswith("RECT"):
            m=re.match(r"(L1|M[1-5])(M[1-5])_",raw)
            assert m, raw
            bottom,top=["li1" if v=="L1" else "met"+v[1:] for v in m.groups()]
            assert bottom==layer and len(points)==1
            via=points[0]
            vias.add((bottom,top,via))
            via_map.setdefault(bottom,set()).add(via)
            via_map.setdefault(top,set()).add(via)
            join((bottom,via),(top,via))
            if bottom=="li1":
                terminals.add(via)
    # Compare centerline continuity at T junctions, crossings and vias.
    for i,(layer,a,b) in enumerate(segments):
        for via in via_map.get(layer,()):
            if touches(via,a,b): join((layer,a),(layer,via))
        for other,c,d in segments[:i]:
            if layer != other: continue
            if any(touches(v,a,b) for v in (c,d)) or any(touches(v,c,d) for v in (a,b)):
                join((layer,a),(layer,c))
            elif (a[0]==b[0]) != (c[0]==d[0]):
                x,y=(a[0],c[1]) if a[0]==b[0] else (c[0],a[1])
                if touches((x,y),a,b) and touches((x,y),c,d):join((layer,a),(layer,c))
    components=Counter(parent(node) for node in tuple(parents))
    access_groups=Counter(parent(("li1",via)) for via in terminals)
    return components, access_groups, terminals

names=("net14100","net11538")
oldhash, old=read_def(folder/"before.def",names)
newhash, new=read_def(folder/f"after-{variant}.def",names)
assert oldhash==newhash,"Changes outside the two affected nets"
def terminals(rows):
    prefix=" ".join(rows[:next(i for i,row in enumerate(rows) if row.startswith("+ ROUTED "))])
    return sorted(re.findall(r"\( (\w+) (\w+) \)",prefix))
print("Same geometry outside the two nets:",oldhash)
for name in names:
    assert terminals(old[name])==terminals(new[name]) and len(terminals(new[name]))=={'net14100':40,'net11538':39}[name]
    oldg,olda,oldt=route_graph(old[name])
    newg,newa,newt=route_graph(new[name])
    if name=="net14100":
        assert len(oldg)==len(newg)==len(olda)==len(newa)==1
    else:
        assert sorted(oldg.values())==sorted(newg.values())
        assert sorted(olda.values())==sorted(newa.values())
    if name=="net11538":
        assert oldt-newt=={(1252350,735250)} and newt-oldt=={(1252350,734910)}
        assert any(s.startswith("NEW li1 ( 1252350 734910 ) ( * 735250 )") for s in new[name])
    else:
        assert oldt==newt
    print(f"{name}: {len(olda)} -> {len(newa)} centerline access groups, {len(newt)} access sites, {len(terminals(new[name]))} terminals")
a=load_report(folder/"before-local.rpt")[0]
b=load_report(folder/f"after-{variant}.rpt")[0]
def target(a):
    return sum(n for (r,l,s,_),n in a.items() if r=='Short' and l=='met1' and s==('net:net11498','net:net14100'))
print(f"Local DRC {sum(a.values())} -> {sum(b.values())}; target short {target(a)} -> {target(b)}")
extra=b-a
print(f"Removed {sum((a-b).values())}, added {sum(extra.values())}")
for marker,n in extra.items(): print(n,marker)
assert target(a)==29 and target(b)==0
print("ACCEPTANCE", "PASS" if not extra else "REJECTED_NEW_DRC")
