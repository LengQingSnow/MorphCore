"""Compare actual DEF net geometry with route syntax made order-independent."""
import hashlib
import json
import sys
from collections import Counter
from pathlib import Path

before,after,out=map(Path,sys.argv[1:])
def read(path):
    fields=hashlib.sha256()
    nets={}
    protected={s:hashlib.sha256() for s in (b"COMPONENTS",b"PINS",b"SPECIALNETS",b"BLOCKAGES")}
    section=None
    with path.open("rb") as stream:
        state=False
        for line in stream:
            keyword=line.split(maxsplit=1)[0] if line.strip() else b""
            if keyword in protected and section is None:
                section=keyword
            if section:
                protected[section].update(line)
                if line.strip()==b"END "+section:
                    section=None
            if line.startswith(b"NETS "):
                state=True
                fields.update(line)
                continue
            if line.startswith(b"END NETS"):
                state=False
            if not state:
                fields.update(line)
                continue
            row=line.strip()
            if row.startswith(b"- "):
                header=[row.rstrip(b";").rstrip()]
                shapes=[]
                name=row.split()[1]
            elif row.startswith((b"+ ROUTED ",b"NEW ",b"+ FIXED ")):
                shapes.append(row.removeprefix(b"+ ROUTED ").removeprefix(b"NEW ").rstrip(b" ;"))
            else:
                header.append(row.rstrip(b";").rstrip())
            if row.endswith(b";"):
                nets[name]=(tuple(header),tuple(sorted(shapes)))
    return fields.hexdigest(),nets,{k.decode():v.hexdigest() for k,v in protected.items()}
ba,a,pa=read(before)
bb,b,pb=read(after)
assert a.keys()==b.keys()
logic=[n.decode() for n in a if a[n][0]!=b[n][0]]
changed=[n.decode() for n in a if a[n][1]!=b[n][1]]
empty=[n.decode() for n in a if a[n][1] and not b[n][1]]
result={"nets":len(a),"non_net_sections_sha_equal":ba==bb,"protected_sections_equal":{k:pa[k]==pb[k] for k in pa},"logical_net_differences":len(logic),
        "changed_wires":len(changed),"lost_wires":len(empty),"first_changed":changed[:20],
        "net14100_wire_retained":"net14100" not in changed}
out.write_text(json.dumps(result,indent=2)+"\n")
print(json.dumps(result))
