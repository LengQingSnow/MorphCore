"""Find candidate repairs that keep all original li1 access points."""
import heapq
import re
import sys
from collections import Counter, defaultdict
from functools import lru_cache
from pathlib import Path

folder = Path(sys.argv[1])
original = Path(sys.argv[2])
case = sys.argv[3]
soft = frozenset(sys.argv[4:])
source = (folder / "compare-v3.py").read_text()
graph = source[source.index("def route_graph"):source.index("names=(")]
exec(graph.replace("return components, access_groups, terminals",
    "return components, [(l,a,b,parent((l,a))) for l,a,b in segments],"
    " [(l,p,parent((l,p))) for l,ps in via_map.items() for p in ps],"
    " {p:parent(('li1',p)) for p in terminals}"))

settings={
 "a-one": {
   "net":"_032950_","cut":(1232110,1258330,721305,722001),
   "regions":[(1225500,713000,1260500,732000),(1225000,701000,1280000,749000),
              (1218000,681000,1308000,807000)],
   "avoid":(1245780,721710,1247480,722150),"layer1":False,
 },
 "a-two": {
   "net":"net12490","cut":(1245450,1254650,721990,722000),
   "regions":[(1240000,717000,1258500,728000),(1230000,708000,1265000,739000),
              (1228000,689000,1298000,758000)],
   "avoid":(1245750,721775,1247600,722145),"layer1":True,
 },
 "b": {
   "net":"net14101","cut":(1246830,1249130,708720,708730),
   "regions":[(1240500,702000,1256200,717000),(1229000,697000,1274000,737000),
              (1223000,682000,1290000,757000)],
   "avoid":(1247220,708420,1248730,709015),"layer1":True,
 },
}
settings["a-near"]={**settings["a-one"],
    "cut":(1246140,1247370,721650,722001),
    "regions":[(1240000,716000,1253500,728000),(1231000,711000,1262000,734000)],
    "avoid":(1245930,721805,1247510,722149),"layer1":True}
settings["a-narrow"]={**settings["a-two"],
    "cut":(1245830,1247790,721990,722000),
    "regions":[(1240200,716000,1253500,729000),(1235000,703000,1260000,736000)],
    "avoid":(1245990,721780,1247530,722150)}
settings["b-narrow"]={**settings["b"],
    "cut":(1247210,1248600,708720,708730),
    "avoid":(1247380,708550,1248250,708880)}
settings["a-offset"]={**settings["a-near"],
     "regions":[(1241700,719100,1250200,725100),(1238800,716400,1252800,728000)]}
settings["a2-offset"]={**settings["a-narrow"],
     "regions":[(1241300,719000,1250800,725100),(1238900,717000,1256500,728000)]}
settings["b-offset"]={**settings["b-narrow"],
     "regions":[(1242000,704100,1254500,714100),(1239700,700700,1259500,719100)]}
cfg=settings[case]
offtrack=(case.endswith("offset"))
target=cfg["net"]
base=[]
with original.open() as handle:
    in_nets=False
    for line in handle:
        if line.startswith("NETS "):
            in_nets=True
        if in_nets and line.lstrip().startswith(f"- {target} "):
            base=[line.strip()]
            for next_line in handle:
                base.append(next_line.strip())
                if next_line.strip().endswith(";"):
                    break
            break
first_end=next(i for i,s in enumerate(base) if s.endswith(";"))
base=base[:first_end+1]
assert base[0].startswith(f"- {target} ")
base[-1]=base[-1].rstrip(" ;")
xl,xr,yl,yr=cfg["cut"]
kept=[]
cut=[]
for row in base:
    m=re.fullmatch(r"(?:\+ ROUTED|NEW) met1 \( (\d+) (\d+)(?: \d+)? \) \( (\d+|\*) (\d+|\*)(?: \d+)? \)",row)
    if m:
        x,y=map(int,m.groups()[:2])
        u,v=(coord if val=="*" else int(val) for coord,val in zip((x,y),m.groups()[2:]))
        if xl<=x<=u<=xr and yl<=y<=v<=yr:
            cut.append(row)
            continue
        if x<xr and u>xl and yl<=y==v<=yr:
            cut.append(row)
            if x<xl:
                kept.append(f"NEW met1 ( {x} {y} ) ( {xl} * )")
            if xr<u:
                kept.append(f"NEW met1 ( {xr} {y} ) ( {u} * )")
            continue
    kept.append(row)
assert cut and kept[-1].startswith("NEW ")

def partition(assignment):
    parts=defaultdict(set)
    for node,label in assignment.items():
        parts[label].add(node)
    return {frozenset(v) for v in parts.values()}

initial_components,_,_,original_access=route_graph(base)
split_components, segments, via_nodes, current_access=route_graph(kept)
assert set(original_access)==set(current_access)
split=defaultdict(set)
for node,group in current_access.items():
    split[original_access[node]].add(group)
pair=[sorted(groups) for groups in split.values() if len(groups)>1]
assert len(pair)==1 and len(pair[0])==2,(split,target)
active=set(pair[0])
print("CASE",case,target,"cut",len(cut),"active groups",
      [list(current_access.values()).count(g) for g in pair[0]],flush=True)
width, spacing, vias = {}, {}, defaultdict(dict)
for raw in (folder / "batch-geometry.log").read_text().splitlines():
    parts = raw.split()
    if parts[0:1] == ["L"]:
        name, w, s, pitch = parts[1:]
        width[name], spacing[name] = int(w), int(s)
    if parts[0:1] == ["V"]:
        via, name, *coords = parts[1:]
        vias[via][name] = tuple(map(int, coords))
spacing.update(via=170, via2=200, via3=200, via4=800)
outer = (1215000, 675000, 1328000, 810000)
tracked = set(spacing)-{"li1","mcon"}
bins = defaultdict(list)
step = 3000

def collect(layer, rect, net):
    if layer not in tracked:
        return
    x1,y1,x2,y2 = rect
    if max(x1,outer[0])>min(x2,outer[2]) or max(y1,outer[1])>min(y2,outer[3]):
        return
    for ix in range(x1//step,x2//step+1):
        for iy in range(y1//step,y2//step+1):
            bins[layer,ix,iy].append((rect,net))

def shift(rect, x, y):
    a,b,c,d=rect
    return a+x,b+y,c+x,d+y

def box(a,b,extension,width):
    if a==b:
        return a[0]-width,a[1]-width,a[0]+width,a[1]+width
    if a[1]==b[1]:
        return min(a[0]-extension[0],b[0]-extension[1]),a[1]-width,max(a[0]+extension[0],b[0]+extension[1]),a[1]+width
    return a[0]-width,min(a[1]-extension[0],b[1]-extension[1]),a[0]+width,max(a[1]+extension[0],b[1]+extension[1])

route = re.compile(r"(?:\+ ROUTED|NEW) (li1|met[1-5])(?: (\d+) \+ SHAPE \w+)? (.*)")
point = re.compile(r"\(\s*(\d+|\*)\s+(\d+|\*)(?:\s+(\d+))?\s*\)\s*")
real_via = re.compile(r"- (\w+) \+ VIARULE (\w+) \+ CUTSIZE (\d+) (\d+) +\+ LAYERS (\w+) (\w+) (\w+) +\+ CUTSPACING (\d+) (\d+) +\+ ENCLOSURE (\d+) (\d+) (\d+) (\d+)(?: +\+ ROWCOL (\d+) (\d+))?")

def rectangles(path):
    mode,net=None,None
    with path.open() as f:
        for raw in f:
            if raw.startswith("VIAS "):
                mode="vias"
            elif raw.startswith(("SPECIALNETS ", "NETS ")):
                mode="routes"
            elif raw.startswith(("END VIAS","END SPECIALNETS","END NETS")):
                mode=None
            if not mode:
                continue
            s=raw.strip()
            if mode=="vias" and s.startswith("- "):
                m=real_via.match(s)
                if m:
                    name,_,cw,ch,bot,cut,top,dx,dy,bex,bey,tex,tey,rows,cols=m.groups()
                    cw,ch,dx,dy,bex,bey,tex,tey,rows,cols=map(int,(cw,ch,dx,dy,bex,bey,tex,tey,rows or 1,cols or 1))
                    # DEF CUTSPACING on generated vias here denotes center pitch.
                    hx=(cw+(cols-1)*dx)//2
                    hy=(ch+(rows-1)*dy)//2
                    vias[name]={bot:(-hx-bex,-hy-bey,hx+bex,hy+bey),
                                cut:(-hx,-hy,hx,hy),
                                top:(-hx-tex,-hy-tey,hx+tex,hy+tey)}
                continue
            if mode!="routes":
                continue
            if s.startswith("- "):
                net=s.split()[1]
                continue
            m=route.match(s)
            if not m:
                continue
            layer,w,raw=m.groups()
            raw=raw.rstrip(" ;")
            points=[]
            extensions=[]
            half=width[layer]//2 if w is None else int(w)//2
            x=y=None
            while raw.startswith("("):
                match=point.match(raw)
                assert match,raw
                px,py,length=match.groups()
                x=x if px=="*" else int(px)
                y=y if py=="*" else int(py)
                points.append((x,y))
                extensions.append(half if length is None else int(length))
                raw=raw[match.end():]
            if not points:
                continue
            if min(p[0] for p in points)>outer[2]+5000 or max(p[0] for p in points)<outer[0]-5000 or min(p[1] for p in points)>outer[3]+5000 or max(p[1] for p in points)<outer[1]-5000:
                continue
            for i,(a,b) in enumerate(zip(points,points[1:])):
                collect(layer,box(a,b,extensions[i:i+2],half),net)
            if raw.startswith("RECT"):
                rect=tuple(map(int,re.findall(r"-?\d+",raw)))
                collect(layer,shift(rect,x,y),net)
            elif raw:
                if raw in vias:
                    for l,r in vias[raw].items():
                        collect(l,shift(r,x,y),net)
                else:
                    raise ValueError((net,layer,raw))


rectangles(original)

@lru_cache(maxsize=200000)
def clear(layer,rect,margin):
    x1,y1,x2,y2=rect
    if layer=="met1":
        x,y,u,v=cfg["avoid"]
        if min(x2,u)>max(x1,x) and min(y2,v)>max(y1,y):
            return False
    gap=spacing[layer]+margin
    for ix in range((x1-gap)//step,(x2+gap)//step+1):
        for iy in range((y1-gap)//step,(y2+gap)//step+1):
            for (a,b,c,d),net in bins.get((layer,ix,iy),()):
                if net in soft or net==target and layer.startswith("met"):
                    continue
                dx=max(x1-c,a-x2,0)
                dy=max(y1-d,b-y2,0)
                if (dx*dx+dy*dy<gap*gap if offtrack else max(dx,dy)<gap):
                    return False
    return True
def tracks(start,end,offset,pitch):
    first=start+(offset-start)%pitch
    return set(range(first,end+1,pitch))


def solve(bounds, margin, relaxed, layer1):
    a,b,c,d=bounds
    y1=tracks(b,d,170,340) if layer1 else set()
    y3=tracks(b,d,340,680)
    y5=tracks(b,d,1700,3400)
    xs=tracks(a,c,460,920)|tracks(a,c,230,460)
    if offtrack:
        xs.update(x+offset for x in tuple(xs) for offset in (-110,-55,55,110) if a<=x+offset<=c)
        y1.update(y+offset for y in tuple(y1) for offset in (-85,-40,40,85) if b<=y+offset<=d)
        y3.update(y+offset for y in tuple(y3) for offset in (-110,-55,55,110) if b<=y+offset<=d)
    ys=y3|y5|y1
    relevant=[]
    for l,u,v,g in segments+[(layer,point,point,grp) for layer,point,grp in via_nodes]:
        if l not in ({"met1","met2","met3","met4","met5"} if layer1 else {"met2","met3","met4","met5"}) or g not in active:
            continue
        if max(u[0],v[0])<a or min(u[0],v[0])>c or max(u[1],v[1])<b or min(u[1],v[1])>d:
            continue
        xs.update(x for x in (u[0],v[0]) if a<=x<=c)
        if l=="met1":
            y1.update(y for y in (u[1],v[1]) if b<=y<=d)
        if l=="met3" and u[1]==v[1]:
            y3.add(u[1])
        relevant.append((l,u,v,g))
    ys=y3|y5|y1
    xs,ys=sorted(xs),sorted(ys)
    xi={x:i for i,x in enumerate(xs)}
    yi={y:i for i,y in enumerate(ys)}
    group_nodes=defaultdict(set)
    for layer,u,v,g in relevant:
        ly=int(layer[-1])
        for x in xs:
            if min(u[0],v[0])<=x<=max(u[0],v[0]):
                group_nodes[g].update((ly,x,y) for y in ys if min(u[1],v[1])<=y<=max(u[1],v[1]))
    if len(group_nodes)!=2 or not all(group_nodes.values()):
        return None
    starts,goals=group_nodes.values()
    print("try",bounds,"margin",margin,"with met1",layer1,"relaxed",relaxed,"sites",len(starts),len(goals),flush=True)
    cost={n:0 for n in starts}
    previous={}
    queue=[(0,n) for n in starts]
    heapq.heapify(queue)
    finish=None
    while queue:
        total,node=heapq.heappop(queue)
        if total!=cost[node]:
            continue
        if node in goals:
            finish=node
            break
        layer,x,y=node
        ix,iy=xi[x],yi[y]
        edges=[]
        if (layer in (1,3,5) and y in (y1 if layer==1 else y3 if layer==3 else y5)) or relaxed and layer in (2,4):
            edges.extend((layer,xs[j],y) for j in (ix-1,ix+1) if 0<=j<len(xs))
        if layer in (2,4) or relaxed and layer in (1,3,5):
            edges.extend((layer,x,ys[j]) for j in (iy-1,iy+1) if 0<=j<len(ys))
        if layer1 and layer in (1,2) and y in y1:
            edges.append((3-layer,x,y))
        if layer in (2,3) and y in y3:
            edges.append((5-layer,x,y))
        if layer in (3,4) and y in y3:
            edges.append((7-layer,x,y))
        if layer in (4,5) and y in y5:
            edges.append((9-layer,x,y))
        for edge in edges:
            nl,nx,ny=edge
            label=""
            if nl==layer:
                l=f"met{layer}"
                half=width[l]//2
                if not clear(l,box((x,y),(nx,ny),(half,half),half),margin):
                    continue
                step_cost=abs(x-nx)+abs(y-ny)
                if layer==1 or (layer in (2,4) and nx!=x) or (layer in (3,5) and ny!=y):
                    step_cost*=4
            else:
                low,high=sorted((layer,nl))
                via=f"M{low}M{high}_PR"
                for choice in (via,via+"_R",via+"_M",via+"_MR"):
                    if choice in vias and all(clear(l,shift(r,x,y),margin) for l,r in vias[choice].items() if l in tracked):
                        label=choice
                        break
                if not label:
                    continue
                step_cost=6500 if high==5 else 3500
            new_cost=total+step_cost
            if new_cost<cost.get(edge,float("inf")):
                cost[edge]=new_cost
                previous[edge]=(node,label)
                heapq.heappush(queue,(new_cost,edge))
    if finish is None:
        print("reached",dict(Counter(n[0] for n in cost)),flush=True)
        return None
    outcome=[]
    node=finish
    while node in previous:
        prev,label=previous[node]
        outcome.append((prev,node,label))
        node=prev
    outcome.reverse()
    compact=[]
    for a,b,via in outcome:
        if compact and not via and not compact[-1][2]:
            start,end,_=compact[-1]
            if start[0]==end[0]==a[0]==b[0] and (start[1]==a[1]==b[1] or start[2]==a[2]==b[2]):
                compact[-1]=(start,b,"")
                continue
        compact.append((a,b,via))
    return cost[finish],compact

def save_candidate(i, rank, route):
    new_rows=[]
    for (l,x,y),(m,u,v),via in route:
        if via:
            new_rows.append(f"NEW met{min(l,m)} ( {x} {y} ) {via}")
        else:
            assert l==m
            if (x,y)>(u,v):
                x,y,u,v=u,v,x,y
            new_rows.append(f"NEW met{l} ( {x} {y} ) ( {u} {v} )")
    graph_after,_,_,pins_after=route_graph(kept+new_rows)
    if partition(pins_after)!=partition(original_access) or len(graph_after)!=len(initial_components):
        print("discarded connectivity mismatch",rank,new_rows,flush=True)
        return False
    out=folder/f"batch-{case}{'-soft' if soft else ''}-{i}.def"
    out.write_text("\n".join(kept+new_rows)+" ;\n",encoding="ascii")
    print("RESULT",out.name,rank,*new_rows,sep="\n",flush=True)
    return True

seen=set()
found=0
for bounds in cfg["regions"]:
    configs=((5,True,cfg["layer1"]),(0,True,cfg["layer1"])) if offtrack else ((25,False,False),(10,True,False),(10,False,cfg["layer1"]),(0,True,cfg["layer1"]))
    for margin,relaxed,layer1 in configs:
        result=solve(bounds,margin,relaxed,layer1)
        if not result:
            continue
        rank,route=result
        key=tuple(route)
        if key in seen:
            continue
        seen.add(key)
        if save_candidate(found+1,rank,route):
            found+=1
        if found>=3:
            break
    if found>=3:
        break
if not found:
    sys.exit("No usable path in selected regions")
