"""Construct a physically typed SRAM schematic copy, keeping the published reference intact."""
from pathlib import Path
import hashlib
import json
import re
import sys

source, layout, output, fault, audit = map(Path,sys.argv[1:6])
raw = source.read_text()
# Source is the published reference with only the PMOS alias normalized by reference.py.
templates={"sram_sp_horiz_wlstrap_p2":561, "sram_sp_rowtapend_replica":8}
pattern = (r"(?im)^(\.SUBCKT (?P<master>sram_sp_horiz_wlstrap_p2|sram_sp_rowtapend_replica) VSS VNB\s+"
           r"X0 VSS VSS VSS VNB )sky130_fd_pr__nfet_01v8"
           r"(?= l=0\.150 nf=1 w=0\.420\s+\.ENDS (?P=master)\s*$)")
corrected,count=re.subn(pattern,r"\g<1>sky130_fd_pr__special_nfet_latch",raw)
assert count==2, "Expected both exact scoped reference primitives"
# Check independent extracted device family, full four-terminal tying and dimensions.
all_ground=[]
for l in layout.read_text().replace("\n+"," ").splitlines():
    w=l.split()
    if w and w[0].startswith("X") and w[1:5]==["vss"]*4:
        assert w[5]=="sky130_fd_pr__special_nfet_latch" and "w=0.42" in w and "l=0.15" in w,l
        all_ground.append(w[0])
assert len(all_ground)==569, "Unexpected count of four-terminal VSS devices"
# Expand the published hierarchy to verify the multiplicity of precisely this unit and
# resolve its local VSS/VNB to actual chip-level nets for each occurrence.
lines=raw.replace("\n+"," ").splitlines()
cells={}
for l in lines:
    w=l.split()
    if not w: continue
    if w[0].lower()==".subckt":
        name=w[1];cells[name]=(w[2:],[])
    elif w[0].startswith("X") and not w[5:6]==["sky130_fd_pr__special_nfet_latch"]:
        if not any("=" in t for t in w): cells[name][1].append(w)
occurrences={k:0 for k in templates}
def audit_hierarchy(name,mapping):
    if name in templates:
        occurrences[name]+=1
        assert {mapping[k] for k in ("VSS","VNB")}=={"vss"}
        return 1
    count=0
    for instance in cells[name][1]:
        sub=instance[-1]
        if sub not in cells: continue
        formals=cells[sub][0]
        assert len(formals)==len(instance[1:-1])
        ports={p:mapping.get(n,"local:"+n) for p,n in zip(formals,instance[1:-1])}
        count+=audit_hierarchy(sub,ports)
    return count
top="sram22_256x32m4w8"
n=audit_hierarchy(top,{p:p for p in cells[top][0]})
assert n==len(all_ground) and occurrences==templates
output.write_text(corrected)
# Fixture changes one real top-level input connection only within the top's instance list.
head,tail=corrected.rsplit(".SUBCKT "+top+" ",1)
header,body=tail.split("\n",1)
changed,edits=re.subn(r"(?m)^(\s*X\S+\s+[^\n]*?)\bclk\b",r"\g<1>we",body,count=1)
assert edits==1 and changed!=body
fault.write_text(head+".SUBCKT "+top+" "+header+"\n"+changed)
audit.write_text(json.dumps(dict(reference_template_edits=count,reference_occurrences=n,by_master=occurrences,
    extracted_grounded_devices=len(all_ground),width_um=.42,length_um=.15,
    original_model="sky130_fd_pr__nfet_01v8",physical_model="sky130_fd_pr__special_nfet_latch",
    terminal_mapping="D=G=S=B=vss in every occurrence",negative_control="one actual clk changed to we; top port list unchanged",
    source_sha256=hashlib.sha256(raw.encode()).hexdigest(),physical_reference_sha256=hashlib.sha256(corrected.encode()).hexdigest()),indent=2)+"\n")
