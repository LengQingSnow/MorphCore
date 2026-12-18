"""Add matching specify arcs to a copy of the upstream SRAM22 functional model."""
import json
from pathlib import Path
import re
import sys


INPUT = Path(sys.argv[1])
SDF = INPUT / "6_final.tt.sdf"
MODEL = INPUT / "sram22_256x32m4w8.v"
lib = SDF.read_text(encoding="utf-8")
scopes = re.findall(
    r' \(CELL\n  \(CELLTYPE "sram22_256x32m4w8"\)(.*?)(?=\n \(CELL|\Z)', lib, re.S
)
assert len(scopes) == 13
arc_regex = re.compile(r"\(IOPATH clk (dout\[\d+\]) ")
check_regex = re.compile(
    r"\((SETUP|HOLD) \((posedge|negedge) ([a-z0-9_]+(?:\[\d+\])?)\) \(posedge clk\) "
)
first = scopes[0]
arcs = arc_regex.findall(first)
checks = check_regex.findall(first)
assert len(arcs) == 32 and len(checks) == 188
assert all(arc_regex.findall(scope) == arcs and check_regex.findall(scope) == checks
           for scope in scopes)
assert all(len(re.findall(r"\(WIDTH \((?:posedge|negedge) clk\)", scope)) == 2
           and "(PERIOD clk " in scope and scope.count("(COND ce == 1'b1") == 32
           for scope in scopes)
lines = [
    "  // SDF paths and checks for post-layout simulation. Values are annotated at load time.",
    "  specify",
]
for pin in arcs:
    lines.append(f"    if (ce == 1'b1) (clk *> {pin}) = (0, 0);")
for operation, edge, pin in checks:
    if operation == "SETUP":
        lines.append(f"    $setup({edge} {pin}, posedge clk, 0);")
    else:
        lines.append(f"    $hold(posedge clk, {edge} {pin}, 0);")
lines.extend([
    "    $width(posedge clk, 0);",
    "    $width(negedge clk, 0);",
    "    $period(posedge clk, 0);",
    "  endspecify",
    "",
])
source = MODEL.read_text(encoding="utf-8")
assert source.count("endmodule") == 1 and "specify" not in source
destination = INPUT / "sram22-specify.v"
destination.write_text("`timescale 1ns/1ps\n" + source.replace("endmodule", "\n".join(lines) + "endmodule"))
bank0 = next(
    scope for scope in scopes if r"(INSTANCE memory\.g_bank\[0\]\.u_mem)" in scope
)
bank0 = bank0.replace(r"(INSTANCE memory\.g_bank\[0\]\.u_mem)", "(INSTANCE ram)", 1)
header = lib.split("\n (CELL\n", 1)[0].replace('"morphcore_soc"', '"sram_probe_dut"', 1)
(INPUT / "sram-bank0-probe.sdf").write_text(
    header + '\n (CELL\n  (CELLTYPE "sram22_256x32m4w8")' + bank0 + "\n)\n",
    encoding="utf-8",
)
print(json.dumps(dict(macros=len(scopes), iopath=len(scopes) * len(arcs),
                      timing_checks=len(scopes) * (len(checks) + 3)), indent=2))
