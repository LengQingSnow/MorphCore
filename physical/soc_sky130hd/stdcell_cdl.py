"""Translate the SKY130HD CDS CDL notation to KLayout-compatible SPICE syntax.

The short model is an ideal wire in SKY130's constant cell. The generated deck
joins its terminals explicitly after loading. Source topology and library files
are retained unchanged.
"""
from pathlib import Path
import re,sys
src,dst=map(Path,sys.argv[1:])
output=[]
last_kind=""
for line in src.read_text().splitlines():
    tokens=line.split()
    if not tokens: output.append(""); continue
    if tokens[0]!="+": last_kind=tokens[0][:1].upper()
    if last_kind=="X" and "/" in tokens:
        if tokens.index("/")!=len(tokens)-2:
            raise ValueError("Unexpected Cadence CDL delimiter: "+line)
        tokens.remove("/")
    if last_kind=="R" and len(tokens)==4 and tokens[-1].lower()=="short":
        tokens[-1]="0"
    if last_kind=="M":
        for i,t in enumerate(tokens):
            m=re.fullmatch(r"(w|l)=([0-9.]+)",t,re.I)
            if m: tokens[i]=m[1]+"="+m[2]+"u"
    output.append(" ".join(tokens))
dst.write_text("\n".join(output)+"\n")
