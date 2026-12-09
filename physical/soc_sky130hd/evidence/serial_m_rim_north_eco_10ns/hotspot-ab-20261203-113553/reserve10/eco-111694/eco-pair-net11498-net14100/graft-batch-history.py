"""Build surgical patches using connected changes from a historical DEF."""
import gzip
import re
import sys
from collections import Counter,defaultdict
from pathlib import Path

folder=Path(sys.argv[1])
base_path=Path(sys.argv[2])
rnd=sys.argv[3]
case=sys.argv[4]
source=(folder/"compare-v3.py").read_text()
graph=source[source.index("def route_graph"):source.index("names=(")]
exec(graph.replace("return components, access_groups, terminals",
    "return components,access_groups,terminals,{p:parent(('li1',p)) for p in terminals}"))

areas={"A":(1244800,721400,1249400,723100),
       "B":(1246000,708000,1249000,710000)}
area=areas[case]
region_names={
 "A":{"_032950_","net12490","_033129_","_033130_","net10717","net12455","net11958","net14077",
      "_033168_","net11577","net12000","net14061","_033131_","_033316_"},
 "B":{"net14101","_033166_","net11167","_032608_","_033164_","_033167_","_033168_","net14116",
      "net11492","net11577","net14026","net14061","_033165_"},
}
names=region_names[case]
pin_re=re.compile(r"\( (\w+) (\w+) \)")
point=re.compile(r"\(\s*(\d+|\*)\s+(\d+|\*)(?:\s+(\d+))?\s*\)")
layer_for=lambda name: "li1" if name=="L1" else "met"+name[1:]
via_re=re.compile(r"(L1|M[1-5])(M[1-5])_.*$")
def segments(row):
    layer,tail=row.split(" ",1)
    coords=[]
    x=y=None
    while tail.startswith("("):
        m=point.match(tail)
        assert m,tail
        a,b,_=m.groups()
        x=x if a=="*" else int(a)
        y=y if b=="*" else int(b)
        coords.append((x,y))
        tail=tail[m.end():].lstrip()
    if tail.startswith("RECT"):
        a,b,c,d=map(int,re.findall(r"-?\d+",tail))
        return [(layer,(x+a,y+b,x+c,y+d))]
    if tail:
        m=via_re.fullmatch(tail)
        assert m,tail
        return [(layer_for(l),(x,y,x,y)) for l in m.groups()]
    return [(layer,(min(a[0],b[0]),min(a[1],b[1]),max(a[0],b[0]),max(a[1],b[1])))
            for a,b in zip(coords,coords[1:])]
def window(rect,pad):
    a,b,c,d=rect
    return a-pad,b-pad,c+pad,d+pad
def touches(a,b):
    return max(a[0],b[0])<=min(a[2],b[2]) and max(a[1],b[1])<=min(a[3],b[3])
def shape_bounds(shapes):
    return tuple(f(b[i] for _,b in shapes) for i,f in enumerate((min,min,max,max)))

def read(path):
    opener=gzip.open if path.suffix==".gz" else open
    sections={}
    active=None
    with opener(path,"rt") as stream:
        net_section=False
        for line in stream:
            if line.startswith("NETS "):
                net_section=True
            if not net_section:
                continue
            if line.startswith("END NETS"):
                break
            s=line.strip()
            if s.startswith("- "):
                active=s.split()[1]
                if active in names:
                    sections[active]=([],[])
            if active not in names:
                continue
            head,body=sections[active]
            if s.startswith(("+ ROUTED ","NEW ")):
                body.append(s.removeprefix("+ ROUTED ").removeprefix("NEW ").rstrip(" ;"))
            else:
                head.append(s)
    assert set(sections)==names
    return sections

def grouping(items):
    groups=[]
    for label,row in items:
        boxes=segments(row)
        touched=[g for g in groups if any(l==k and touches(a,b) for l,a in boxes for k,b in g[1])]
        combo=[(label,row)],list(boxes)
        for prior in touched:
            groups.remove(prior)
            combo[0].extend(prior[0])
            combo[1].extend(prior[1])
        groups.append(combo)
    return groups

def rows_for(routes):
    return ["+ ROUTED "+routes[0],*("NEW "+r for r in routes[1:])]

def part(access, fixed):
    p=defaultdict(set)
    for coord,g in access.items():
        if coord in fixed:
            p[g].add(coord)
    return {frozenset(s) for s in p.values()}

now=read(base_path)
past=read(folder/f"batch-history-r{rnd}.def.gz")
result={}
for name in sorted(names):
    head,cur=now[name]
    old_head,prev=past[name]
    i=set(pin_re.findall(" ".join(head)))
    j=set(pin_re.findall(" ".join(old_head)))
    assert i==j,name
    cur_count,prev_count=Counter(cur),Counter(prev)
    removed,new=(cur_count-prev_count),(prev_count-cur_count)
    if not removed and not new:
        continue
    group=grouping([(-1,row) for row in removed.elements()]+[(1,row) for row in new.elements()])
    c0, a0, p0, g0=route_graph(rows_for(cur))
    data=[]
    for margin in (0,400,1200,3000,7000):
        focus=window(area,margin)
        chosen=[g for g in group if any(touches(b,focus) for _,b in g[1])]
        if not chosen:
            continue
        subtract=Counter(r for entries,_ in chosen for sign,r in entries if sign<0)
        add=Counter(r for entries,_ in chosen for sign,r in entries if sign>0)
        final_counter=cur_count-subtract+add
        final=list(final_counter.elements())
        c1, a1, p1, g1=route_graph(rows_for(final))
        match=len(p0)==len(p1) and len(p0-p1)==len(p1-p0)
        standard=(len(c0)==len(c1) and sorted(a0.values())==sorted(a1.values()) and part(g0,p0&p1)==part(g1,p0&p1))
        old_connected=len(c1)==1 and len(a1)==1 and len(p1)==len(i)
        if not match or not (standard or old_connected):
            continue
        all_boxes=[shape for _,boxes in chosen for shape in boxes]
        bounds=shape_bounds(all_boxes)
        span=(bounds[2]-bounds[0])+(bounds[3]-bounds[1])
        data.append((span,sum(subtract.values())+sum(add.values()),bounds,subtract,add,final,len(p0-p1)))
    if data:
        _,_,bounds,subtract,add,final,moved=min(data,key=lambda j:j[:2])
        result[name]=(head,final,bounds,subtract,add,moved)
        print("PATCH",name,len(i),sum(subtract.values()),sum(add.values()),bounds,"moved APs",moved,flush=True)
    else:
        print("SKIPPED",name,len(removed),len(new),flush=True)
for n,(head,final,bounds,sub,add,moved) in result.items():
    out=folder/f"graft-{case}-r{rnd}-{n}.def"
    out.write_text("\n".join(head+rows_for(final))+" ;\n",encoding="ascii")
if not result:
    sys.exit("No connected historical patches")
