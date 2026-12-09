"""Screen archived SoC M5 segments against the widened bank test stripes."""

from collections import Counter
import json
from pathlib import Path
import re
import sys

source, old, proposed = map(Path, sys.argv[1:])
bound=(1385000,740000,1676640,1162880)
old_geometry=json.loads(old.read_text())
new_geometry=json.loads(proposed.read_text())
routes1=old_geometry["stripes"]
routes2=new_geometry["stripes"]
start=re.compile(r"^(?:\+ (ROUTED|FIXED|COVER)|NEW) met5 (.*)")
point=re.compile(r"^\(\s*(-?\d+|\*)\s+(-?\d+|\*)(?:\s+-?\d+)?\s*\)\s*")
coords=[]
signal_layers=Counter()
count=0
pure_via_only=0
with source.open() as f:
    active=False
    for line in f:
        s=line.strip()
        if s.startswith("NETS "):
            active=True
        elif s=="END NETS":
            break
        if not active:
            continue
        if s.startswith("- "):
            key=s.split()[1]
        m=start.match(s)
        if not m:
            continue
        previous=None
        tail=m[2]
        n=0
        while hit:=point.match(tail):
            x,y=hit.groups()
            current=(previous[0] if x=="*" else int(x),previous[1] if y=="*" else int(y))
            if previous is not None and current!=previous:
                box=(min(current[0],previous[0]),min(current[1],previous[1]),
                     max(current[0],previous[0]),max(current[1],previous[1]))
                if box[0]<=bound[2] and box[2]>=bound[0] and box[1]<=bound[3] and box[3]>=bound[1]:
                    coords.append((key,box))
                    signal_layers[key]+=1
                count+=1
            n+=1
            previous=current
            tail=tail[hit.end():]
        if n==1 and previous is not None and "via" in tail.lower():
            x,y=previous
            if bound[0]<=x<=bound[2] and bound[1]<=y<=bound[3]:
                pure_via_only+=1


def interaction(routes):
    # Nominal 1.60-µm routing wire and 1.60-µm M5 spacing, a screening envelope.
    return sorted({key for key,b in coords for row in routes
                   if max(0,row["low_dbu"]-b[3]-800,b[1]-800-row["high_dbu"]) < 1600})


old_width=sum(row["width_dbu"] for row in routes1)
new_width=sum(row["width_dbu"] for row in routes2)
results={
    "scope":"DEF explicit ordinary M5 planar segments within bank bbox; nominal-width interval screen only",
    "archived_m5_segments_full_soc":count,
    "archived_m5_segments_in_bbox":len(coords),
    "archived_m5_via_only_records_in_bbox":pure_via_only,
    "archived_m5_net_counts_in_bbox":dict(signal_layers),
    "raw_spacing_screen_nets_before":interaction(routes1),
    "raw_spacing_screen_nets_after":interaction(routes2),
    "aggregate_width_um_before":old_width/1000,
    "aggregate_width_um_after":new_width/1000,
    "added_horizontal_metal_area_inside_macro_bbox_um2":(new_width-old_width)*(bound[2]-bound[0])/1e6,
    "stripe_width_histogram_dbu":dict(Counter(s["width_dbu"] for s in routes2)),
}
print(json.dumps(results,indent=2))
