"""Prepare a macro-boundary-only LVS comparison from the unmodified ORFS extraction deck."""
from pathlib import Path
import re,sys
import xml.etree.ElementTree as ET

platform,destination=map(Path,sys.argv[1:])
physical=Path(__file__).resolve().parent
source=(physical/"reference/sram22_256x32m4w8.spice").read_text().splitlines()
header=next(i for i,line in enumerate(source) if line.lower().startswith(".subckt sram22_256x32m4w8 "))
lines=[source[header]]
while header+1 < len(source) and source[header+1].startswith("+"):
    header+=1
    lines.append(source[header])
pins=" ".join(lines).replace("+"," ").split()[2:]
assert len(pins)==82 and len(set(pins))==82, (len(pins),pins)
(destination/"sram22-blackbox.cdl").write_text("\n".join(lines)+"\n.ENDS sram22_256x32m4w8\n")

xml=ET.parse(platform/"lvs/sky130hd.lylvs")
body=xml.find("text")
text=body.text
text=text.replace("report($report_file)","report_lvs($report_file)")
assert "\nalign\n" in text
text=text.replace("\nalign\n","""
# KLayout extracts real GDS conductors first. Checking the named hard-macro
# interface on both sides prevents interchangeable unnamed SRAM pins.
design_name = "sram22_256x32m4w8"
layout_macro = netlist.each_circuit.find { |c| c.name.downcase == design_name }
ref_macro = schematic.each_circuit.find { |c| c.name.downcase == design_name }
raise "Missing SRAM in extracted/reference netlist" if !layout_macro || !ref_macro
expected = %w[LIBPINLIST].map(&:upcase).sort
[["layout", layout_macro], ["schematic", ref_macro]].each do |side, c|
  names = c.each_pin.map { |p| p.name.upcase }.sort
  puts "SRAM_INTERFACE #{side}: #{names.join(',')}"
  raise "Incomplete or ambiguous SRAM ports in #{side}" unless names == expected
end
top_layout = netlist.circuit_by_name(source.cell_name)
top_ref = schematic.each_circuit.find { |c| c.name.upcase == source.cell_name.upcase }
raise "Missing top-level circuit" unless top_layout && top_ref
[[top_layout,layout_macro], [top_ref,ref_macro]].each do |top,macro|
  count = top.each_subcircuit.count { |sub| sub.circuit_ref == macro }
  raise "Expected #{$num_macros} SRAMs on #{top.name}, got #{count}" unless count == $num_macros.to_i
end
blank_circuit(layout_macro.name)
blank_circuit(ref_macro.name) unless ref_macro.name == layout_macro.name
align
""".replace("LIBPINLIST"," ".join(pins)))
text=text.replace('  puts "ERROR : Netlists don\'t match"', '  raise "ERROR : Netlists don\'t match"')
body.text=text
xml.write(destination/"system-hier.lylvs",encoding="utf-8",xml_declaration=True)
