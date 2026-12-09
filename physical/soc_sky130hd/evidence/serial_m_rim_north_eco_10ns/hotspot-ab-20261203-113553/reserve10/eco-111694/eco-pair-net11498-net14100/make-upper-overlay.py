"""Build an overlay from the screened upper-layer path."""
import sys
from pathlib import Path

folder=Path(sys.argv[1])
path=[
    (2,1187490,688500), (3,1187490,688500), (3,1192090,688500),
    (4,1192090,688500), (4,1192090,742900), (3,1192090,742900),
    (3,1184730,742900), (2,1184730,742900), (2,1184730,740180),
]
remove={
    "NEW met1 ( 1250870 735250 ) ( 1252810 * )",
    "NEW met1 ( 1252810 735250 ) M1M2_PR",
}
source=(folder/"net14100-v2.def").read_text().splitlines()
assert sum(line.strip() in remove for line in source)==len(remove)
out=[line for line in source if line.strip() not in remove]
last=next(i for i,l in enumerate(out) if l.rstrip().endswith(";") and l.strip().startswith(("NEW ", "+ ROUTED")))
new=[]
for (l,x,y),(m,u,v) in zip(path,path[1:]):
    if l==m:
        assert (x==u)!=(y==v)
        if (x,y)>(u,v):
            x,y,u,v=u,v,x,y
        new.append(f"      NEW met{l} ( {x} {y} ) ( {u} {v} )")
    else:
        assert (x,y)==(u,v) and abs(l-m)==1
        low,high=sorted((l,m))
        new.append(f"      NEW met{low} ( {x} {y} ) M{low}M{high}_PR")
out[last]=out[last].rstrip().removesuffix(";").rstrip()
out[last+1:last+1]=new
out[last+len(new)]+=" ;"
(folder/"net14100-upper.def").write_text("\n".join(out)+"\n",newline="\n")
