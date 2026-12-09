"""Isolate the actual standard-cell masters referenced by this routed GDS."""
import json
from pathlib import Path
import pya
li=pya.Layout()
li.read(gds)
top=li.top_cell()
names=sorted({s.cell.name for s in top.each_inst() if s.cell.name.startswith("sky130_fd_sc_hd__")})
opt=pya.SaveLayoutOptions()
opt.clear_cells()
attrs={}
for name in names:
    cell=li.cell(name)
    opt.add_cell(cell.cell_index())
    if "__fill_" in name or "__diode_" in name:
        info={}
        for i in li.layer_indices():
            layer=li.get_info(i)
            shapes=list(cell.shapes(i).each())
            if shapes:
                info[f"{layer.layer}/{layer.datatype}"]=[str(s) for s in shapes[:9]]
        attrs[name]=info
li.write(output_gds,opt)
Path(masters).write_text("\n".join(names)+"\n")
Path(pin_shapes).write_text(json.dumps(attrs,indent=2)+"\n")

