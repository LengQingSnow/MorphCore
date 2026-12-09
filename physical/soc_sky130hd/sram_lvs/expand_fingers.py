"""Reconstruct per-finger MOS terms from SRAM22's upstream auCDL multiplicities."""
from collections import Counter
from decimal import Decimal
from pathlib import Path
import hashlib
import json
import sys

src, cdl, dest, fault, output=map(Path,sys.argv[1:6])
groups={}
for line in cdl.read_text().splitlines():
    t=line.split()
    if not t or not t[0].startswith("X"): continue
    p=dict(pair.split("=",1) for pair in t[6:] if "=" in pair)
    groups[t[0]]=(t[1:6],Decimal(p["w"]),Decimal(p["l"]),int(p["m"])*int(p["mult"]))
assert len(groups)==11 and Counter(g[-1] for g in groups.values())=={2:10,4:1}
out=[]
in_amp=False
seen=[]
for line in src.read_text().splitlines():
    t=line.split()
    if t[:2]==[".SUBCKT","sramgen_sp_sense_amp"]: in_amp=True
    if t and t[0].upper()==".ENDS": in_amp=False
    if in_amp and t and t[0] in groups:
        nodes,w,l,n=groups[t[0]]
        params=dict(pair.split("=",1) for pair in t[6:])
        assert nodes==t[1:6] and Decimal(params["l"])==l and Decimal(params["w"])==w and int(params["nf"])==n
        seen.append(t[0])
        # Express the intended m × mult via real parallel primitives; the Netgen setup deletes nf.
        for i in range(n):
            out.append(f"  {t[0]}__finger_{i} "+" ".join(t[1:6])+f" l={l} nf=1 w={w}")
    else: out.append(line)
assert set(seen)==set(groups) and len(seen)==len(groups)
text="\n".join(out)+"\n"
dest.write_text(text)
# A nonzero width error in a signal-bearing sense amplifier must be detected.
needle="XSWOP__finger_0 outp clk VDD VDD sky130_fd_pr__pfet_01v8 l=0.15 nf=1 w=1.00"
assert text.count(needle)==1
fault.write_text(text.replace(needle,needle[:-4]+"0.50"))
output.write_text(json.dumps(dict(templates=len(seen),original_reference_multiplicity={k:v[-1] for k,v in groups.items()},
    physical_reference_sha256=hashlib.sha256(text.encode()).hexdigest(),senseamp_source_sha256=hashlib.sha256(cdl.read_bytes()).hexdigest(),
    negative_control="One of two 1.00 um SWOP fingers changed to 0.50 um; connectivity unchanged."),indent=2)+"\n")
