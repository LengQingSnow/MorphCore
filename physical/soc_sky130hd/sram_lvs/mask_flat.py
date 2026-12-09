"""Preserve all polygon masks before the technology reader interprets composite contacts."""
import pya
layout=pya.Layout()
layout.read(input_gds)
source=layout.top_cell()
assert source.name=="sram22_256x32m4w8"
flat=pya.Layout()
flat.dbu=layout.dbu
dest=flat.create_cell(source.name)
for layer in layout.layer_indices():
    out=flat.layer(layout.get_info(layer))
    # Region copies polygonal geometry, including paths and boxes, with instance transforms.
    # Keep individual shapes; boundary coincidences are interpreted by the technology reader.
    region=pya.Region(source.begin_shapes_rec(layer))
    dest.shapes(out).insert(region)
    texts=0
    for sh in source.shapes(layer).each():
        if sh.is_text():
            dest.shapes(out).insert(sh.text)
            texts+=1
    if region.count() or texts:
        print(str(layout.get_info(layer)), region.count(), texts)
flat.write(output_gds)
