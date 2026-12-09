"""Issue a local hierarchical verdict only when all exact-design proofs and fault controls agree."""
import argparse
from collections import Counter
import hashlib,json
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("folder",type=Path)
p.add_argument("macro_count",type=int)
a=p.parse_args()
out=a.folder
read=lambda name:json.loads((out/name).read_text())
master=read("../verdict.json")
embedded=read("embedded-master.json")
layout=read("wire-partition.json")
fault=read("bridge-net-partition.json")
wrong=read("pin-swap-control.json")
leaves=read("hd-leaves/leaf-verdicts.json")
def hashes(path):
    return [line.split(maxsplit=1)[0] for line in (out/path).read_text().splitlines() if line.strip()]
def sha(path):
    v=hashlib.sha256()
    with path.open("rb") as f:
        for part in iter(lambda:f.read(2**20),b""):v.update(part)
    return v.hexdigest()
g=hashes("embedded-inputs.sha256")
assert g[0]=="fdce2603a8750c3ac24d950c67255d58fde1647e98bb45255376a55f94e440ed"
assert g[1]==hashes("hd-leaves/inputs.sha256")[0]==hashes("geometry-extract-inputs.sha256")[1]
assert master["external_pins"]==82 and master["merged_devices"]==74092 and        not any(master["normalized"].values())
assert len(embedded["transforms"])==a.macro_count and not embedded["errors"]
assert embedded["top"]==layout["top"] and embedded["master"]=="sram22_256x32m4w8"
assert layout["instances_by_master"][embedded["master"]]==a.macro_count
assert not any(layout[k] for k in ("opens","shorts","missing_cells","unexpected_cells","missing_or_ambiguous_terminals","extra_named_pins","unexpectedly_connected","top_devices_outside_qualified_cells"))
assert set(layout["instances_by_master"])=={e["master"] for e in leaves}|{embedded["master"]}
assert leaves and all(e["passed"] for e in leaves)
assert len({e["master"] for e in leaves})==len(leaves)
assert fault["shorts"] and wrong["shorts"] and wrong["opens"]
checks={name:sha(out/name) for name in ["embedded-master.json","wire-partition.json","bridge-net-partition.json","pin-swap-control.json","hd-leaves/leaf-verdicts.json","intended-pins.tsv","physical-pins.tsv","boundaries.lylvs"]}
s=dict(verdict="PASS, hierarchical GDS versus routed implementation netlist",top=layout["top"],
       gds_sha256=g[1],odb_sha256=hashes("intended-odb.sha256")[0],sram_instances=a.macro_count,sram_gds_sha256=g[0],
       positions=layout["positions_in_odb"],external_ports=layout["external_port_count"],
       routed_nets=layout["distinct_intended_nets"],assigned_terminals=layout["physically_assigned_terminals"],
       expected_unconnected=layout["expected_unconnected"],bulk_coordinate_probes=layout["bulk_pin_coordinate_probes"],
       standard_cell_results=dict(Counter(c["disposition"] for c in leaves)),
       upper_level_opens=0,upper_level_shorts=0,bridge_shorts=fault["shorts"],oracle_wrong_pin=wrong["changed_oracle_pin"],
       sha256=checks)
(out/"hierarchical-verdict.json").write_text(json.dumps(s,indent=2)+"\n")
print(json.dumps({k:v for k,v in s.items() if k!="sha256"},indent=2))

