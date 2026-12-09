"""Combine the staged signal placement and the verified SPECIALNETS geometry."""

import hashlib
from pathlib import Path
import sys


signal,pdn,out=map(Path,sys.argv[1:])


def read_section(path,name):
    start=name+" "
    end="END "+name
    with path.open(encoding="ascii") as f:
        section=[]
        for line in f:
            if line.startswith(start):
                section.append(line)
            elif section:
                section.append(line)
                if line.strip()==end:
                    return section
    raise ValueError(f"Missing {name} in {path}")


base_vias=read_section(pdn,"VIAS")
signal_vias=read_section(signal,"VIAS")
assert set(base_vias[1:-1])==set(signal_vias[1:-1]), "Incompatible turning and enclosure definitions"
special=read_section(pdn,"SPECIALNETS")
previous=read_section(signal,"SPECIALNETS")
assert [s.strip() for s in special if s.startswith("    - ")]==[s.strip() for s in previous if s.startswith("    - ")]
assert special[0]=="SPECIALNETS 2 ;\n"
with signal.open(encoding="ascii") as source, out.open("w",encoding="ascii",newline="\n") as dest:
    grabbed=False
    for line in source:
        if line.startswith("SPECIALNETS "):
            grabbed=True
            dest.writelines(special)
        elif grabbed:
            if line.strip()=="END SPECIALNETS":
                grabbed=False
        else:
            dest.write(line)
assert not grabbed
print("Original signal placement and PG terminal declarations retained")
print("SPECIALNETS sha256", hashlib.sha256("".join(special).encode()).hexdigest())
