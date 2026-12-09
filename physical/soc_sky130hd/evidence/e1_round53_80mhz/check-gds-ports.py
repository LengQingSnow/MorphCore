import json
import pya
layout = pya.Layout()
layout.read(input_gds)
top = layout.cell("morphcore_soc")
assert top is not None
targets = {"gpio_i[2]", "gpio_i[4]", "uart_rx_i", "uart_tx_o", "gpio_i[3]", "gpio_i[5]", "clk_i"}
found = {name: [] for name in sorted(targets)}
for idx in layout.layer_indexes():
    layer = layout.get_info(idx)
    for s in top.shapes(idx).each():
        if not s.is_text():
            continue
        label = s.text
        if label.string in found:
            p = label.trans.disp
            found[label.string].append([layer.layer, layer.datatype, p.x * layout.dbu, p.y * layout.dbu])
print(json.dumps(found,indent=2))
