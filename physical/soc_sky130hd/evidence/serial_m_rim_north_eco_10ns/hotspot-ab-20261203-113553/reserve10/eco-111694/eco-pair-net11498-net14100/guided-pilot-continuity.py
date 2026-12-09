import json
import re
import sys
from collections import Counter
from pathlib import Path

p,q=map(Path,sys.argv[1:])
helpers=Path("/out/compare-v3.py").read_text()
exec(helpers[helpers.index("def route_graph"):helpers.index("names=(")])
names={"_032950_":5,"_033129_":2,"_033130_":2}
actual={}
with p.open() as f:
    ready=False
    active=None
    for row in f:
        if row.startswith("NETS "):
            ready=True
        if not ready:continue
        if row.startswith("END NETS"):break
        line=row.strip()
        if line.startswith("- "):
            active=line.split()[1]
        if active in names:
            actual.setdefault(active,[]).append(line)
found={}
for name,count in names.items():
    rows=actual[name]
    prefix=" ".join(rows[:next(i for i,s in enumerate(rows) if s.startswith("+ ROUTED "))])
    ports=set(re.findall(r"\( (\w+) (\w+) \)",prefix))
    comps,access,points=route_graph(rows)
    assert len(ports)==count and len(comps)==1 and len(access)==1 and len(points)==count,(name,len(ports),len(comps),len(access),len(points))
    found[name]={"terminals":len(ports),"routed_components":len(comps),"li1_access_sites":len(points)}
q.write_text(json.dumps(found,indent=2)+"\n")
