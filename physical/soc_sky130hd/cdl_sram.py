"""Convert the published Substrate primitive spelling into SPICE MOS syntax for KLayout.

Keep each terminal, device family, L/W and finger-count value. L/W in the vendor
X-model call are numeric micrometres. Standard MOS primitives take SI units.
Leave the published SPICE unchanged and generate a separate reference.
"""
import re
import sys
from pathlib import Path
from collections import Counter

original, dest = map(Path, sys.argv[1:3])
out, devices = [], Counter()
for number,line in enumerate(original.read_text().splitlines(),1):
    tokens = line.split()
    if len(tokens)>=7 and tokens[0].startswith("X") and tokens[5].startswith("sky130_fd_pr__"):
        if not all(k in tokens[5] for k in ("fet",)):
            raise ValueError(f"Unexpected device at {number}: {tokens[5]}")
        devices[tokens[5]] += 1
        # Prefix the full original instance name, so names remain unique within a subcircuit.
        tokens[0]="M"+tokens[0]
        for i,token in enumerate(tokens[6:],6):
            if token.lower().startswith(("l=","w=")):
                key,value=token.split("=",1)
                if not re.fullmatch(r"[0-9.]+",value):
                    raise ValueError(f"Unknown L/W unit at {number}: {token}")
                tokens[i]=f"{key}={value}u"
        line="  "+" ".join(tokens)
    out.append(line)
dest.write_text("\n".join(out)+"\n")
print(dict(devices))
