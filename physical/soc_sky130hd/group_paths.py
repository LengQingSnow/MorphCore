"""Summarize OpenSTA -format json checks. OpenSTA serializes time here in seconds."""
import argparse
from collections import defaultdict
import json
from pathlib import Path
import re

parser = argparse.ArgumentParser()
parser.add_argument("report", type=Path)
args = parser.parse_args()
def category(pin):
    if pin.startswith("npu.cmd.u_engine.u_fetch."): return "npu.conv_fetch"
    if pin.startswith("npu.cmd.u_engine.u_post.u_gemm.u_npu."): return "npu.array_and_scratch"
    if pin.startswith("npu.cmd.u_engine.u_post.u_gemm."): return "npu.gemm_scheduler"
    if pin.startswith("npu.cmd.u_engine.u_post."): return "npu.postprocess"
    if pin.startswith("npu.cmd.u_engine."): return "npu.command_engine"
    if pin.startswith("npu."): return "npu.mmio"
    if pin.startswith("cpu.u_ibex_core."):
        return ".".join(pin.split(".")[:3])
    if pin.startswith("cpu."): return "cpu.wrapper"
    if pin.startswith("memory.g_bank"): return "soc.sram22"
    if pin.startswith("memory."): return "soc.mem_controller"
    return pin.split(".",1)[0].split("[",1)[0].split("/",1)[0]

def reg(pin):
    return re.sub(r"(?:\[\d+\])?\$_.*","",pin).split("/",1)[0]
rows=json.loads(args.report.read_text())["checks"]
groups=defaultdict(list)
pairs=defaultdict(list)
for row in rows:
    groups[row["path_group"]].append(row)
    if row["slack"]<0 and row["path_group"]=="core_clock":
        pairs[(category(row["startpoint"]),category(row["endpoint"]))].append(row)
print("Time ns. Counts refer only to this sample, max 500 distinct endpoints per group.")
for key,items in groups.items():
    print(f"{key}: {len(items)} paths, {sum(x['slack']<0 for x in items)} negative, worst {min(x['slack'] for x in items)*1e9:.3f} ns")
print("\nlaunch -> capture | count | worst (ns) | worst launch pin -> capture pin")
for (start,end),items in sorted(pairs.items(),key=lambda i:min(x["slack"] for x in i[1])):
    worst=min(items,key=lambda r:r["slack"])
    print(f"{start} -> {end} | {len(items)} | {worst['slack']*1e9:.3f} | {worst['startpoint']} -> {worst['endpoint']}")
regs=defaultdict(list)
for row in groups["core_clock"]:
    if row["slack"] < 0:
        regs[(reg(row["startpoint"]),reg(row["endpoint"]))].append(row["slack"])
print("\nWorst register pairs (bit suffixes grouped), ns")
for pair,slacks in sorted(regs.items(),key=lambda kv:min(kv[1]))[:22]:
    print(f"{min(slacks)*1e9:8.3f} | n={len(slacks):3} | {pair[0]} -> {pair[1]}")
