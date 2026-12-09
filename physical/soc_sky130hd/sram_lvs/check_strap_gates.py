"""Use KLayout to sample the original GDS masks beneath every grounded strap NMOS."""
from pathlib import Path
from collections import Counter
import re
import json
import pya

layout=pya.Layout()
layout.read(gds)
top=layout.top_cell()
layers={n:layout.find_layer(a,b) for n,a,b in (("diff",65,20),("poly",66,20),("coreid",81,2),("nsdm",93,44))}
samples=[]
for line in Path(ext).open():
    if not line.startswith("device msubckt sky130_fd_pr__special_nfet_latch "):continue
    if "l=30 w=84 " not in line:continue
    if re.findall(r'"([^"]*)"',line)!=["vss"]*4:continue
    _,_,_,x,y,*_=line.split()
    # The ext row specifies a grid square interior to the gate; sample its centre.
    px,py=int(x)*5+2,int(y)*5+2
    pixel=pya.Box(px-1,py-1,px+1,py+1)
    coverage={name:(pya.Region(top.begin_shapes_rec_overlapping(idx,pixel.enlarged(1000))) & pya.Region(pixel)).area()
              for name,idx in layers.items()}
    samples.append(dict(x_dbu=px,y_dbu=py,**coverage))
errors=[r for r in samples if any(r[name]!=4 for name in layers)]
result=dict(gds_top=top.name,coordinates_dbu_um=layout.dbu,gate_samples=len(samples),
            all_four_masks_covering_gate=len(samples)-len(errors),error_samples=errors[:10],all_samples=samples)
Path(output).write_text(json.dumps(result,indent=2)+"\n")
assert len(samples)==569 and not errors,result["error_samples"]
print("PASS 569/569 four-terminal ground devices lie in diff & poly & NSDM & COREID on original masks.")
