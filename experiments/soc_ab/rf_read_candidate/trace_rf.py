"""Locate the shared register-file read mux in the real placed SoC timing paths."""
from collections import Counter
from pathlib import Path
import json
import re

project = Path(__file__).resolve().parents[3]
physical = project / "physical/soc_sky130hd"
timing = physical / "evidence/ibex_wb_10ns/3_place-setup-paths.json"
netlist = physical / "artifacts/results/sky130hd/morphcore_soc/ibex_wb_10ns/1_synth.v"
checks = json.loads(timing.read_text())["checks"]
setup = [row for row in checks if (row["path_group"], row["path_type"]) == ("core_clock", "max")]
print("Core setup paths", len(setup))
for start, count in Counter(row["startpoint"] for row in setup).most_common():
    print("launch", count, start)
shared = ["_052874_", "_054304_", "_054307_", "_054311_"]
for name in shared:
    count = sum(name in {p["instance"] for p in row["source_path"]} for row in setup)
    print("paths through", name, count)
example = min(setup, key=lambda row: row["slack"])
print("first path", example["endpoint"], "slack_ns", format(example["slack"] * 1e9, ".3f"))
for p in example["source_path"]:
    if p["instance"] in shared or p["pin"] == example["startpoint"]:
        print(p["pin"], "arrival_ns", format(p["arrival"] * 1e9, ".3f"))
text = netlist.read_text()
for name in ("_052874_", "_052875_", "_054304_", "_054307_", "_054310_", "_054311_"):
    cell = re.search(r"^  sky130_fd_sc_hd__\w+ " + name + r" \(\n.*?^  \);", text, re.M | re.S)
    if not cell:
        raise ValueError(f"Mapped instance {name} missing from {netlist}")
    print(cell.group())
