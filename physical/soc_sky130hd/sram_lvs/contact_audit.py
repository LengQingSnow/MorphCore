"""KLayout physical cross-check of terminal-net mismatches named by Magic/Netgen."""
from collections import Counter
import gzip
import json
from pathlib import Path
import re
import pya

out=Path(outdir)
with gzip.open(out/"flat-comparison.json.gz","rt") as f:
    bad=json.load(f)[-1]["badnets"]
ends={n:ts[0][0] for n,ts in bad[0][0] if len(ts)==1 and ts[0][1]=="1|3" and ts[0][2]==1}
assert len(ends)==388
with gzip.open(out/"flat-extraction.ext.gz","rt") as f:
    coords={}
    for line in f:
        w=line.split()
        if w[:1]==["node"] and w[1].strip('"') in ends:
            coords[w[1].strip('"')]=(int(w[4]),int(w[5]),w[6])
    assert len(coords)==len(ends)

layout=pya.Layout()
layout.read(gds)
top=layout.top_cell()
assert top.name=="sram22_256x32m4w8" and abs(layout.dbu-0.001)<1e-9
# SKY130 drawn poly L=0.15 µm corresponds to 30 internal units, hence 5 nm/unit.
diff,tap,poly,licon,li,mcon,m1=[layout.find_layer(a,b) for a,b in [(65,20),(65,44),(66,20),(66,44),(67,20),(67,44),(68,20)]]
assert min(diff,tap,poly,licon,li,mcon,m1)>=0
def shapes(layer,box):
    return pya.Region(top.begin_shapes_rec_overlapping(layer,box)) & pya.Region(box)
records=[]
counter=Counter()
for name,(x,y,kind) in coords.items():
    xx,yy=5*x,5*y
    r=6500
    box=pya.Box(xx-r,yy-r,xx+r,yy+r)
    active=(shapes(diff,box)+shapes(tap,box))-shapes(poly,box)
    cuts=shapes(licon,box)
    spots=list(active.interacting(pya.Region(pya.Box(xx-1,yy-1,xx+1,yy+1))).each_merged())
    if len(spots)!=1:
        raise RuntimeError(f"ambiguous Magic node location {name} {len(spots)}")
    component=pya.Region(spots[0])
    b=component.bbox()
    if b.left<=box.left or b.right>=box.right or b.bottom<=box.bottom or b.top>=box.top:
        raise RuntimeError(f"component exceeds geometric search window {name}")
    active_cuts=cuts & component
    contacts=active_cuts.count()
    connected_li=shapes(li,box).merged().interacting(active_cuts)
    li_cuts=(connected_li & shapes(mcon,box))
    contacted_li=(active_cuts & connected_li).count()
    contacted_met1=(li_cuts & shapes(m1,box)).count()
    nearby=cuts.count()
    assert nearby>0
    records.append(dict(net=name,raw_type=kind,x_um=xx*layout.dbu,y_um=yy*layout.dbu,
                        active_bbox_dbu=[b.left,b.bottom,b.right,b.top],physical_licon_cuts=contacts,licon_with_li=contacted_li,mcon_with_m1_nearby=contacted_met1,
                        all_licon_in_window=nearby))
    counter[(kind,contacts,contacted_li,contacted_met1>0)]+=1
result=dict(gds_top=top.name,gds_dbu_um=layout.dbu,magic_unit_um=0.005,
            summary=[dict(type=k[0],contacts=k[1],licon_with_li=k[2],local_m1=k[3],nets=n) for k,n in sorted(counter.items())],
            sites=records)
(out/"contact-audit.json").write_text(json.dumps(result,indent=2)+"\n")
print(result["summary"])
