"""Limit changes to the historic crossovers needed to try the two hotspots."""
import re,sys
from collections import Counter
from pathlib import Path

d=Path(sys.argv[1])
src=(d/"compare-v3.py").read_text()
exec(src[src.index("def route_graph"):src.index("names=(")])
names={"net14101","net11167","_032950_"}
wires={}
with (d/"after-upper.def").open() as f:
    net=None
    state=False
    for row in f:
        if row.startswith("NETS "):
            state=True
        if row.startswith("END NETS"):
            break
        if not state:
            continue
        row=row.strip()
        if row.startswith("- "):
            net=row.split()[1]
        if net in names:
            wires.setdefault(net,[]).append(row)

edits={
 "net14101":{
  "NEW met1 ( 1246830 708730 ) ( 1246985 * )":[
   "NEW met1 ( 1246830 708730 ) ( 1247290 * )",
   "NEW met1 ( 1247290 708390 ) ( * 708730 )",
   "NEW met1 ( 1247290 708390 ) ( 1248635 * )",
   "NEW met1 ( 1248635 708390 ) ( * 708730 )",
   "NEW met1 ( 1248635 708730 ) ( 1255110 * )",
  ],
  "NEW met1 ( 1246985 708720 ) ( * 708730 )":[],
  "NEW met1 ( 1246985 708720 ) ( 1247650 * )":[],
  "NEW met1 ( 1247650 708720 ) ( * 708730 )":[],
  "NEW met1 ( 1247650 708730 ) ( 1247780 * )":[],
  "NEW met1 ( 1247780 708720 ) ( * 708730 )":[],
  "NEW met1 ( 1247780 708720 ) ( 1248210 * )":[],
  "NEW met1 ( 1248210 708720 ) ( * 708730 )":[],
  "NEW met1 ( 1248210 708730 ) ( 1255110 * )":[],
 },
 "net11167":{
  "NEW met1 ( 1248110 708390 ) ( 1248210 * )":[],
  "NEW met1 ( 1248110 708390 ) ( * 709070 )":[],
  "NEW met1 ( 1248110 709070 ) ( 1248210 * )":[],
  "NEW li1 ( 1248210 708390 ) L1M1_PR_MR":["NEW li1 ( 1248210 708730 ) L1M1_PR_MR"],
  "NEW met1 ( 1248210 709070 ) M1M2_PR":["NEW met1 ( 1248210 708730 ) M1M2_PR"],
 },
 "_032950_":{
  "NEW met1 ( 1247370 721650 ) ( * 721990 )":["NEW met1 ( 1246140 721650 ) ( 1247370 * )"],
  "NEW met1 ( 1246830 721990 ) ( 1247370 * )":[],
  "NEW met1 ( 1246830 721990 ) ( * 722000 )":[],
  "NEW met1 ( 1246550 722000 ) ( 1246830 * )":[],
  "NEW met1 ( 1246550 721920 ) ( * 722000 )":[],
  "NEW met1 ( 1246140 721920 ) ( 1246550 * )":[],
  "NEW met1 ( 1246140 721650 ) ( * 721920 )":[],
 },
}
for name,rows in wires.items():
    fix=edits[name]
    assert Counter(r for r in rows if r in fix)==Counter(fix.keys()), name
    candidate=[r for row in rows for r in fix.get(row,[row])]
    assert len(candidate)>0
    comps, groups, sites=route_graph(rows)
    nc, ng, ns=route_graph(candidate)
    assert len(comps)==len(nc) and sorted(groups.values())==sorted(ng.values()) and len(sites)==len(ns)
    if name=="net11167":
        assert sites-ns=={(1248210,708390)} and ns-sites=={(1248210,708730)}
    else:
        assert sites==ns
    (d/f"manual-local-{name}.def").write_text("\n".join(candidate)+"\n")
