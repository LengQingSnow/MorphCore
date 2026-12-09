from collections import Counter, defaultdict
from pathlib import Path
import json, math, re

out = Path("/out")
log = Path("/previous/round-5/drt.log").read_text(errors="replace")
pattern = re.compile(r"DRT-1010.*begin=\(([-.\d]+),\s*([-.\d]+)\) end=\(([-.\d]+),\s*([-.\d]+)\), layer (\S+) on net (.+)")
errors = [((round(float(x)*1000),round(float(y)*1000),round(float(u)*1000),round(float(v)*1000)), layer, name.strip())
          for x,y,u,v,layer,name in pattern.findall(log)]
sample = {"net9436","net7617","net2460","net13290","net14506","net2459","net2464","SRAM_CLK_LEAF_2_OUT14303","SRAM_CLK_LEAF_9_OUT14310","SRAM_CLK_LEAF_8_OUT14309"}
sample.update(n for _,_,n in errors)
route = re.compile(r"^(?:\+ (?:ROUTED|FIXED|COVER)|NEW) (\w+) (.*)")
point = re.compile(r"\(\s*(-?\d+|\*)\s+(-?\d+|\*)(?:\s+-?\d+)?\s*\)\s*")
by_net = defaultdict(list)
matched = set()
all_diagonal = []
segments = 0
active = False
with Path("/tmp/round53-readonly.def").open() as source:
    for line in source:
        if line.startswith("NETS "):
            active = True
        if line.startswith("END NETS"):
            break
        if not active:
            continue
        s = line.strip()
        if s.startswith("- "):
            name = s.split()[1]
        m = route.match(s)
        if not m:
            continue
        layer,rest = m.groups()
        points = []
        x = y = None
        while (pt := point.match(rest)):
            a,b = pt.groups()
            if a!="*": x=int(a)
            if b!="*": y=int(b)
            if x is None or y is None:
                raise ValueError(f"Missing base point on {name}")
            points.append((x,y))
            rest=rest[pt.end():]
        for a,b in zip(points,points[1:]):
            segments += 1
            if a[0]!=b[0] and a[1]!=b[1]:
                all_diagonal.append((name,layer,a,b))
            if name in sample:
                by_net[name].append((layer,a,b))
assert active and segments > 100000
macros = []
for line in (out/"source-geometry.tsv").read_text().splitlines():
    f=line.split("\t")
    if f[0]=="MACRO":
        macros.append((f[1],tuple(map(int,f[3:7]))))

def pin_distance(point, box):
    x,y=point
    a,b,c,d=box
    return math.hypot(max(0,a-x,x-c), max(0,b-y,y-d))

detail=[]
for (x,y,u,v),layer,name in errors:
    geo=[(a,b) for l,a,b in by_net[name] if l==layer]
    equal = any({a,b}=={(x,y),(u,v)} for a,b in geo)
    macro,dist=min(((n,min(pin_distance((x,y),box),pin_distance((u,v),box))) for n,box in macros),key=lambda x:x[1])
    detail.append({"net":name,"layer":layer,"reported_segment_dbu":[x,y,u,v],
                   "stored_exact_segment":equal,"nearest_sram":macro,"nearest_sram_um":round(dist/1000,4)})
result={"scope":"explicit NETS planar path-segment coordinates in DEF exported from archived ODB",
        "planar_segments":segments,"saved_diagonal_count":len(all_diagonal),
        "historical_round5_messages":len(errors),"historical_exact_reproduced":sum(d["stored_exact_segment"] for d in detail),
        "sram_count":len(macros),"details":detail,"saved_diagonal_examples":all_diagonal[:20]}
(out/"source-segment-audit.json").write_text(json.dumps(result,indent=2)+"\n")
print({k:v for k,v in result.items() if k!="details"},flush=True)
