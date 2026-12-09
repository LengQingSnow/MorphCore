"""Reject missing or unmatched SRAM boundaries even if a proof only sees shared names."""
import re
import sys
from pathlib import Path

widths = {"clk":1, "ce":1, "we":1, "rstb":1, "wmask":4, "addr":8, "din":32, "dout":32}
def ports(path):
    ports = {}
    inside = False
    for line in Path(path).open(encoding="utf8"):
        if line.startswith("module "):
            inside = line.strip().split()[-1] == r"\morphcore_soc"
        if not inside or not line.startswith("  wire "):
            continue
        direction = re.search(r"\b(input|output|inout) \d+\b", line)
        if direction:
            width = re.search(r"\bwidth (\d+)\b", line)
            name = line.strip().split()[-1].lstrip("\\")
            ports[name] = (direction.group(1), int(width[1]) if width else 1)
    return ports

a,b = (ports(path) for path in sys.argv[1:])
if a != b:
    raise SystemExit(f"Port mismatch: gold-only={a.items()-b.items()} gate-only={b.items()-a.items()}")
main = {"clk_i":("input",1),"rst_ni":("input",1),"uart_rx_i":("input",1),
        "uart_tx_o":("output",1),"gpio_i":("input",8),"gpio_o":("output",8)}
groups={}
for name,sig in a.items():
    if name in main:
        if sig != main[name]:
            raise SystemExit(f"Incorrect top port {name}: {sig}")
        continue
    instance,pin=name.rsplit(".",1)
    if pin not in widths or sig != ("input" if pin=="dout" else "output",widths[pin]):
        raise SystemExit(f"Unexpected port {name}: {sig}")
    groups.setdefault(instance,set()).add(pin)
if len(a) != len(main)+len(widths)*13 or len(groups)!=13 or any(p!=set(widths) for p in groups.values()):
    raise SystemExit(f"Incomplete boundary {len(a)} ports, groups={groups}")
print(f"LEC_BOUNDARY_OK {len(main)} SoC ports; {len(groups)} SRAMs x {len(widths)} pin buses; inputs and outputs matched by name, width and direction.")
