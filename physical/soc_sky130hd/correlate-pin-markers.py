"""Match marker sources to actual connected pins on nearby placed cells."""
import csv
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path
from route_marker_io import load_report

earlier, later, geometry = map(Path, sys.argv[1:])
a, _ = load_report(earlier)
b, _ = load_report(later)
# 1000 database units per micrometre, verified by export-signal-cell-boxes.tcl.
tile = 10000
by_tile = defaultdict(list)
with geometry.open() as stream:
    for r in csv.DictReader(stream, delimiter="\t"):
        x0,y0,x1,y1 = map(int, (r["x0_dbu"],r["y0_dbu"],r["x1_dbu"],r["y1_dbu"]))
        c = (r["inst"], r["master"], x0, y0, x1, y1, set(r["signal_nets"].split()))
        # Include near-edge source pairs even when the marker center is just outside.
        for i in range((x0-1000)//tile,(x1+1000)//tile+1):
            for j in range((y0-1000)//tile,(y1+1000)//tile+1):
                by_tile[i,j].append(c)

def diagnose(markers):
    outcomes, masters, instances = Counter(),Counter(),Counter()
    master_instances = defaultdict(set)
    samples = []
    for (rule,layer,sources,box), count in markers.items():
        nets = {s[4:] for s in sources if s.startswith("net:")}
        if len(nets)<2:
            outcomes["fewer_than_two_named_nets"]+=count
            continue
        # Full bbox center in units of 1/20000 micrometre; cell DBUs are 1/1000 um.
        sx,sy=box[0]+box[2],box[1]+box[3]
        choices=[]
        for name,master,x0,y0,x1,y1,pins in by_tile[sx//(20*tile),sy//(20*tile)]:
            if not nets.issubset(pins):
                continue
            dx=max(20*x0-sx,0,sx-20*x1); dy=max(20*y0-sy,0,sy-20*y1)
            if max(dx,dy)<=20000:
                choices.append((max(dx,dy),name,master))
        if not choices:
            outcomes["no_matching_cell_within_1um"]+=count
            continue
        distance,name,master=min(choices)
        outcomes["all_sources_on_cell_containing_center" if distance==0 else "all_sources_on_cell_within_1um"]+=count
        masters[master]+=count
        instances[name,master]+=count
        master_instances[master].add(name)
        if len(samples)<20:
            samples.append({"instance":name,"master":master,"rule":rule,"layer":layer,"sources":sources,"bbox_um":[i/10000 for i in box]})
    return {"total":sum(markers.values()),"by_relation":dict(outcomes),
            "top_masters":[{"master":k,"markers":n,"distinct_instances":len(master_instances[k])} for k,n in masters.most_common(15)],
            "top_instances":[{"instance":k[0],"master":k[1],"markers":n} for k,n in instances.most_common(15)],"examples":samples}

print(json.dumps({"stable":diagnose(a&b),"later_only":diagnose(b-(a&b))},indent=2))
