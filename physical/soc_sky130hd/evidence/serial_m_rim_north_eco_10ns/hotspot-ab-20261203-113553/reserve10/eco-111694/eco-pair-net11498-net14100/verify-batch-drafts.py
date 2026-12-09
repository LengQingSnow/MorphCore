"""Verify the saved batch trials against the last accepted candidate."""
import hashlib
import re
import sys
from pathlib import Path
from collections import Counter, defaultdict

root,folder=map(Path,sys.argv[1:])
sys.path.insert(0,str(root))
from route_marker_io import load_report
src=(folder/"compare-v3.py").read_text()
helpers=src[src.index("def read_def"):src.index("names=(")]
exec(helpers.replace("return components, access_groups, terminals",
                     "return components,access_groups,terminals,{p:parent(('li1',p)) for p in terminals}"))
moved={
 "_033166_":{(1248670,709070):(1249160,707710)},
 "net11167":{(1248210,708730):(1248210,708390)},
}
pins=defaultdict(list)
for line in (folder/"batch-check-pins.log").read_text().splitlines():
    if not line.startswith("PIN "):
        continue
    _,net,pin,orient,*coords=line.split()
    x,y,a,b,c,d=map(int,coords)
    sx=-1 if orient in {"MY","R180"} else 1
    sy=-1 if orient in {"MX","R180"} else 1
    assert orient in {"R0","R180","MY","MX"},orient
    pins[net].append((pin,min(x+sx*a,x+sx*c),min(y+sy*b,y+sy*d),
                      max(x+sx*a,x+sx*c),max(y+sy*b,y+sy*d)))
def part(nodes,aliases=None):
    groups=defaultdict(set)
    for p,g in nodes.items():
        groups[g].add(aliases.get(p,p) if aliases else p)
    return {frozenset(s) for s in groups.values()}
def hits(net,point):
    return {pin for pin,a,b,c,d in pins[net] if a<=point[0]<=c and b<=point[1]<=d}
def geometry(rows):
    return Counter(r.removeprefix("+ ROUTED ").removeprefix("NEW ").rstrip(" ;")
                   for r in rows if r.startswith(("+ ROUTED ","NEW ")))
def scope(change,bounds):
    for row in change:
        xy=re.match(r"\w+ (.*)",row)[1]
        coords=[]
        x=y=None
        while xy.startswith("("):
            m=re.match(r"\(\s*(\d+|\*)\s+(\d+|\*)(?:\s+\d+)?\s*\)\s*",xy)
            assert m,row
            a,b=m.groups()
            x=x if a=="*" else int(a)
            y=y if b=="*" else int(b)
            coords.append((x,y))
            xy=xy[m.end():]
        for x,y in coords:
            assert bounds[0]+1000<=x<=bounds[2]-1000 and bounds[1]+1000<=y<=bounds[3]-1000, (row,bounds)
def kinds(m):
    counts=Counter()
    for (rule,layer,nets,_),n in m.items():counts[rule,layer,nets]+=n
    return counts
variants={
"A": (("_032950_",),(1230000,716000,1274100,737000),("net:_032950_","net:net12490"),27),
"B": (("net14101","net11167","_033166_","_032608_"),(1236000,704000,1257900,721100),("net:_033166_","net:net14101"),18),
}
for side,(names,box,target,n) in variants.items():
    label=f"{side}-best-draft"
    log=(folder/f"trial-{label}.log").read_text()
    assert f"BATCH_TRIAL_COMPLETE {label}" in log
    old_hash,old=read_def(folder/"after-upper.def",names)
    new_hash,new=read_def(folder/f"trial-{label}.def",names)
    assert old_hash==new_hash,label
    for name in names:
        p=lambda rows:set(re.findall(r"\( (\w+) (\w+) \)"," ".join(rows[:next(i for i,s in enumerate(rows) if s.startswith("+ ROUTED "))])))
        assert p(old[name])==p(new[name])
        oldc,_,old_access,old_map=route_graph(old[name])
        newc,_,new_access,new_map=route_graph(new[name])
        remap=moved.get(name,{})
        assert new_access-old_access==remap.keys()
        assert old_access-new_access==set(remap.values())
        assert len(oldc)==len(newc) and part(old_map)==part(new_map,remap)
        for q,b in remap.items():
            match=hits(name,b)&hits(name,q)
            assert len(match)==1,(name,b,q,match)
            print(f"{name}: {b} and {q} both hit {match.pop()}")
        a,b=geometry(old[name]),geometry(new[name])
        scope((a-b)+(b-a),box)
        print(f"{label} {name}: {len(p(old[name]))} ITerms; same endpoint graph; changes within checked area")
    for portion in ("focus","area"):
        a=load_report(folder/f"trial-{side}-base-{portion}.rpt")[0]
        b=load_report(folder/f"trial-{label}-{portion}.rpt")[0]
        ka,kb=kinds(a),kinds(b)
        sig=("Short","met1",target)
        assert ka[sig]==n and kb[sig]==0
        extra=b-a
        print(f"{label} {portion}: {sum(a.values())} -> {sum(b.values())}; "
              f"target {n} -> 0; exact new markers {sum(extra.values())}; "
              f"new/worsened source-pair counts {sum((kb-ka).values())}")
        assert extra, "Unexpected pass, review actual candidate for promotion"
print("BATCH_TRIALS_SAVED_WITH_DRC_REMAINING")
