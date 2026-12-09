"""Connect two existing neighboring SRAM data nets with a real bridge in a copy of the routed GDS."""
import json
from pathlib import Path
import pya
layout=pya.Layout()
layout.read(original)
top=layout.top_cell()
macro=layout.cell("sram22_256x32m4w8")
# Pick a placed physical SRAM whose two intended data nets are distinct. An
# unused or read-only bank can have deliberately tied inputs.
placements={}
pinmap={}
for line in Path(oracle).read_text().splitlines():
    fields=line.split("\t")
    if fields[0]=="TOP":
        dbu=int(fields[2])
    elif fields[0]=="CELL":
        _,name,master,orient,x,y=fields
        pinmap={}
        if master==macro.name:
            placements[(round(int(x)/dbu/layout.dbu),round(int(y)/dbu/layout.dbu))]=(name,pinmap)
    elif fields[0]=="PIN":
        pinmap[fields[1]]=fields[2]
instance=None
for inst in top.each_inst():
    if inst.cell_index!=macro.cell_index(): continue
    pos=inst.trans.disp
    name,pins=placements[(pos.x,pos.y)]
    if pins.get("din[0]") and pins.get("din[1]") and pins["din[0]"]!=pins["din[1]"]:
        instance=inst
        break
assert instance is not None
wanted=("din[0]","din[1]")
labels={k:set() for k in wanted}
for i in layout.layer_indices():
    info=layout.get_info(i)
    if info.datatype!=5 or info.layer not in (67,68,69,70,71,72):
        continue
    for shape in macro.shapes(i).each():
        if shape.is_text() and shape.text.string in labels:
            local=shape.text.trans.disp
            point=instance.trans * pya.Point(local.x,local.y)
            labels[shape.text.string].add((info.layer,point.x,point.y))
pairs=[(abs(a[1]-b[1])+abs(a[2]-b[2]),a,b) for a in labels[wanted[0]]
       for b in labels[wanted[1]] if a[0]==b[0]]
distance,a,b=min(pairs)
assert distance>0
layer=layout.layer(a[0],20)
width=round(.2/layout.dbu)
pts=[pya.Point(a[1],a[2]),pya.Point(a[1],b[2]),pya.Point(b[1],b[2])]
pts=[p for i,p in enumerate(pts) if i==0 or p!=pts[i-1]]
top.shapes(layer).insert(pya.Path(pts,width,width//2,width//2))
layout.write(fault_gds)
details=dict(top=top.name,instance=name,targets=wanted,target_nets=[pins[p] for p in wanted],dbu_um=layout.dbu,master_transform=str(instance.trans),
             points_dbu=[[p.x,p.y] for p in pts],layer=[a[0],20],width_dbu=width)
Path(report).write_text(json.dumps(details,indent=2)+"\n")
print(details)

