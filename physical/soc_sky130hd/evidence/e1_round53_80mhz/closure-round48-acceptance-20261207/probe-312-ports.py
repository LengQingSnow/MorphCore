"""Report actual GDS metal at traced top-level signal labels."""

import json
from pathlib import Path
import pya


layout=pya.Layout()
layout.read(input_gds)
top=layout.cell("morphcore_soc")
result={}
for name,(layer,x,y) in {
    "clk_i":(70,1719600,273700),"gpio_i[2]":(70,400,976820),
    "gpio_i[4]":(69,888950,242),"uart_rx_i":(70,400,877540),
    "uart_tx_o":(69,888030,242),
}.items():
    at=pya.Point(x,y)
    query=pya.Box(x-1200,y-1200,x+1200,y+1200)
    metal=layout.find_layer(layer,20)
    boxes=[]
    for shape in top.shapes(metal).each_overlapping(query):
        b=shape.bbox()
        net=shape.property(1)
        if not b.contains(at) and net!=name:
            continue
        boxes.append({"net":str(net),"bbox":[b.left,b.bottom,b.right,b.top],
                      "contains":b.contains(at), "interior":b.left<x<b.right and b.bottom<y<b.top})
    result[name]=boxes
Path(output_json).write_text(json.dumps(result,indent=2)+"\n")
print(result,flush=True)
