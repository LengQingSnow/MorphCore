"""Use ORFS's installed SKY130 extraction connectivity rules, before netlist simplification."""
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
pdk, output = map(Path, sys.argv[1:])
tree = ET.parse(pdk)
text = tree.find("text")
body = text.text
rules = body[body.index("# layers definitions"):body.index("# Actually performs the extraction")]
# SKY130 pwell.pin markers are actual GDS polygons on 122/16. The stock
# 236/0 provisioning layer omits them inside device-free spacers. Their
# non-isolated silicon is substrate, never supply metal. Keep the existing
# PDK bulk rule and its normal contact path from PTAP to the routing layers.
token = "SUB = polygons(236, 0)"
assert rules.count(token) == 1
rules = rules.replace(token, token + " | (polygons(122, 16) - (NWELL | DNWELL))")
text.text = """source($gds)
deep
threads(2)
""" + rules + """
n = netlist
t = n.circuit_by_name(source.cell_name)
raise "top circuit missing" unless t
# Probe each filler at the actual coordinates of its pwell pin marker.
# Some device-free subcircuits omit VNB in their subcircuit pin list.
raw = source.layout
markers={}
raw.each_cell do |cell|
  next unless cell.name =~ /sky130_fd_sc_hd__(fill_|diode_)/
  shape = cell.shapes(raw.layer(122,16)).each.find { |q| !q.is_text? }
  next unless shape
  markers[cell.name]=shape.bbox.center.to_dtype(raw.dbu)
end
File.open($out, "w") do |f|
  f.puts ["TOP",t.name].join("\\t")
  f.puts ["TOP_DEVICE_COUNT",t.each_device.count].join("\\t")
  t.each_device { |dev| f.puts ["TOP_DEVICE",dev.device_class.name,dev.name].join("\\t") }
  t.each_net do |net|
    f.puts ["NAMED",net.name,net.cluster_id].join("\\t") unless net.name.empty?
  end
  t.each_subcircuit do |s|
    f.puts ["CELL",s.circuit_ref.name,s.trans.to_s].join("\\t")
    if markers[s.circuit_ref.name]
      pos=s.trans * markers[s.circuit_ref.name]
      picked=l2n_data.probe_net(SUB.data,pos)
      f.puts ["PROBE","VNB",picked ? picked.cluster_id : "",picked ? picked.circuit.name : "",pos.to_s].join("\\t")
    end
    s.circuit_ref.each_pin do |p|
      net=s.net_for_pin(p.id)
      f.puts ["PIN",p.name,net ? net.cluster_id : ""].join("\\t")
    end
  end
end
"""
tree.write(output, encoding="utf-8", xml_declaration=True)

