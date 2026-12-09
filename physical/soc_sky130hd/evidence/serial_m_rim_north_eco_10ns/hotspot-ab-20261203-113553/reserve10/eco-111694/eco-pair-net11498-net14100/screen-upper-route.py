"""Screen upper-layer paths to reconnect the two halves of net14100."""
import heapq
import re
import sys
from collections import Counter, defaultdict
from functools import lru_cache
from pathlib import Path

folder = Path(sys.argv[1])
old = (folder / "compare-v3.py").read_text()
graph = old[old.index("def route_graph"):old.index("names=(")]
exec(graph.replace("return components, access_groups, terminals",
                   "return [(layer,a,b,parent((layer,a))) for layer,a,b in segments], access_groups"))
wire = (folder / "net14100-v2.def").read_text().splitlines()
remove = {
    "NEW met1 ( 1250870 735250 ) ( 1252810 * )",
    "NEW met1 ( 1252810 735250 ) M1M2_PR",
}
cut_wire = [s for s in wire if s.strip() not in remove]
segments, access = route_graph([s.strip() for s in cut_wire])
assert len(access) == 2 and sum(access.values()) == 40

width, spacing, vias = {}, {}, defaultdict(dict)
for raw in (folder / "upper-geometry.log").read_text().splitlines():
    parts = raw.split()
    if parts[0:1] == ["L"]:
        name, w, s, pitch = parts[1:]
        width[name], spacing[name] = int(w), int(s)
    if parts[0:1] == ["V"]:
        via, name, *coords = parts[1:]
        vias[via][name] = tuple(map(int, coords))
spacing.update(via=170, via2=200, via3=200, via4=800)
outer = (1151000, 651000, 1262000, 772000)
tracked = set(spacing) - {"met1", "via"}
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
            if layer=="li1":
                continue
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

rectangles(folder/"before.def")

@lru_cache(maxsize=300000)
def clear(layer,rect,margin=0):
    gap=spacing[layer]+margin
    x1,y1,x2,y2=rect
    for ix in range((x1-gap)//step,(x2+gap)//step+1):
        for iy in range((y1-gap)//step,(y2+gap)//step+1):
            for (a,b,c,d),net in bins.get((layer,ix,iy),()):
                if net=="net14100" and layer.startswith("met"):
                    continue
                if x1-c<gap and a-x2<gap and y1-d<gap and b-y2<gap:
                    return False
    return True

def tracks(start,end,offset,pitch):
    first=start+(offset-start)%pitch
    return set(range(first,end+1,pitch))

def solve(bounds, margin, relaxed=False):
    a,b,c,d=bounds
    y3=tracks(b,d,340,680)
    y5=tracks(b,d,1700,3400)
    x4=tracks(a,c,460,920)
    xs=set(x4) | tracks(a,c,230,460)
    ys=y3|y5
    relevant=[]
    for l,u,v,g in segments:
        if l not in {"met2","met3"}:
            continue
        if max(u[0],v[0])<a or min(u[0],v[0])>c or max(u[1],v[1])<b or min(u[1],v[1])>d:
            continue
        xs.update(x for x in (u[0],v[0]) if a<=x<=c)
        if l=="met3" and u[1]==v[1]:
            y3.add(u[1])
        relevant.append((l,u,v,g))
    ys=y3|y5
    xs,ys=sorted(xs),sorted(ys)
    xi={x:i for i,x in enumerate(xs)}
    yi={y:i for i,y in enumerate(ys)}
    group_nodes=defaultdict(dict)
    for layer,u,v,g in relevant:
        for x in xs:
            if not min(u[0],v[0])<=x<=max(u[0],v[0]):
                continue
            for y in y3:
                if not min(u[1],v[1])<=y<=max(u[1],v[1]):
                    continue
                n=(3,x,y)
                if layer=="met3":
                    group_nodes[g][n]=False
                else:
                    group_nodes[g][(2,x,y)]=False
    if len(group_nodes)!=2:
        return None
    starts,goals=group_nodes.values()
    print("attachments",len(starts),len(goals),bounds,margin,relaxed,flush=True)
    distance={n:3000 if via else 0 for n,via in starts.items()}
    previous={}
    queue=[(value,n) for n,value in distance.items()]
    heapq.heapify(queue)
    finish=None
    total=float("inf")
    while queue:
        cost,node=heapq.heappop(queue)
        if cost!=distance[node]:
            continue
        if cost>=total:
            break
        layer,x,y=node
        if node in goals and cost+(3000 if goals[node] else 0)<total:
            finish,total=node,cost+(3000 if goals[node] else 0)
        next_steps=[]
        ix,iy=xi[x],yi[y]
        if layer in (3,5) or relaxed and layer in (2,4):
            for j in (ix-1,ix+1):
                if 0<=j<len(xs):
                    next_steps.append((layer,xs[j],y))
        if layer in (2,4) or relaxed and layer in (3,5):
            for j in (iy-1,iy+1):
                if 0<=j<len(ys):
                    next_steps.append((layer,x,ys[j]))
        if layer in (2,3) and y in y3:
            next_steps.append((5-layer,x,y))
        if layer in (3,4) and y in y3:
            next_steps.append((7-layer,x,y))
        if layer in (4,5) and y in y5:
            next_steps.append((9-layer,x,y))
        for nl,nx,ny in next_steps:
            if nl==layer:
                l=f"met{layer}"
                half=width[l]//2
                if not clear(l,box((x,y),(nx,ny),(half,half),half),margin):
                    continue
                pitch_cost=abs(x-nx)+abs(y-ny)
                if (layer in (2,4) and nx!=x) or (layer in (3,5) and ny!=y):
                    pitch_cost*=4
            else:
                v=f"M{min(layer,nl)}M{max(layer,nl)}_PR"
                if not all(clear(l,shift(r,x,y),margin) for l,r in vias[v].items()):
                    continue
                pitch_cost=3500 if min(layer,nl)==3 else 6500
            nxt=(nl,nx,ny)
            if cost+pitch_cost<distance.get(nxt,float("inf")):
                distance[nxt]=cost+pitch_cost
                previous[nxt]=node
                heapq.heappush(queue,(distance[nxt],nxt))
    if finish is None:
        print("Reached",Counter(n[0] for n in distance),"sources",list(starts)[:6],"targets",list(goals)[:6],flush=True)
        return None
    path=[finish]
    while path[-1] in previous:
        path.append(previous[path[-1]])
    path.reverse()
    if starts[path[0]]:
        path.insert(0,(2,*path[0][1:]))
    if goals[path[-1]]:
        path.append((2,*path[-1][1:]))
    merged=[path[0]]
    for i in range(1,len(path)-1):
        l0,x0,y0=merged[-1]
        l1,x1,y1=path[i]
        l2,x2,y2=path[i+1]
        if l0==l1==l2 and (x0==x1==x2 or y0==y1==y2):
            continue
        merged.append(path[i])
    merged.append(path[-1])
    return total,merged

solutions=[]
regions={"local":(1243000,729000,1256500,741000),
         "west":(1167000,707000,1201000,746000),
         "east":(1194000,728000,1259000,765000),
         "full":(1152500,653000,1260000,770000)}
for name,region in regions.items():
    for margin,relaxed in [(25,False),(5,True),(0,True)]:
        result=solve(region,margin,relaxed)
        if result:
            score,path=result
            print(name,margin,score,path,flush=True)
            solutions.append((name,margin,score,path))
            break
if not solutions:
    sys.exit("No path found on candidate tracks")
for name,margin,score,path in solutions:
    print("RESULT",name,margin,score," ".join(f"{l},{x},{y}" for l,x,y in path))
