"""Edit route-guide rectangles for three nets while keeping pin access."""
import sys
from pathlib import Path

root=Path("/out/guided-a-20261204")
src=root/"guide-before.guide"
dest=root/"guide-a.guide"
targets={"_032950_","_033129_","_033130_"}
grid=6900
cut=(1242000,717600,1248900,724500)

def subtract(rect, region):
    a,b,c,d=rect
    x,y,z,t=region
    il,ir=max(a,x),min(c,z)
    ib,it=max(b,y),min(d,t)
    if il>=ir or ib>=it:
        return [rect]
    return [(p,q,r,s) for p,q,r,s in
            [(a,b,il,d),(ir,b,c,d),(il,b,ir,ib),(il,it,ir,d)] if p<r and q<s]

adds={
 "_032950_":[
     (1235100,717600,1242000,724500,"met2"),
     (1248900,717600,1255800,724500,"met2"),
     (1235100,717600,1255800,724500,"met3"),
 ],
 "_033129_":[
     (1242000,717600,1248900,724500,"met2"),
     (1242000,717600,1248900,724500,"met3"),
 ],
 "_033130_":[
     (1235100,717600,1248900,724500,"met2"),
     (1235100,717600,1248900,724500,"met3"),
 ],
}
for candidate in adds.values():
    assert all(all(v%grid==0 for v in rect[:4]) for rect in candidate)

active=None
shapes=[]
done=set()
with src.open(encoding="ascii") as fi,dest.open("w",encoding="ascii") as fo:
    for raw in fi:
        row=raw.strip()
        if active:
            if row==")":
                assert any(x[-1]=="li1" for x in shapes),active
                before=set(shapes)
                if active=="_032950_":
                    shapes=[(*p,l) for *bbox,l in shapes
                            for p in (subtract(bbox,cut) if l=="met1" else [bbox])]
                after=set(shapes)|set(adds[active])
                assert after!=before,(active,before)
                for r in sorted(after):
                    fo.write(" ".join(map(str,r))+"\n")
                print(active, "removed", sorted(before-after), "added",sorted(after-before))
                fo.write(raw)
                done.add(active)
                active=None
            elif row=="(":
                fo.write(raw)
            else:
                *box,l=row.split()
                assert len(box)==4,row
                shapes.append((*map(int,box),l))
        else:
            fo.write(raw)
            if row in targets:
                active=row
                shapes=[]
assert done==targets
