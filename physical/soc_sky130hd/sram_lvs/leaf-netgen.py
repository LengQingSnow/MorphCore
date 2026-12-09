"""Compare each physical master to the untouched individual subcircuit in the installed PDK."""
from pathlib import Path
import collections,gzip,hashlib,json,re,subprocess,sys
std,setup,out=map(Path,sys.argv[1:])
tops=Path("masters.list").read_text().split()
ref=std.read_bytes()
circuits={m[1].decode():m[0]+b"\n" for m in re.finditer(rb"(?ims)^\.subckt\s+(\S+) [^\n]*\n.*?^\.ends[^\n]*",ref)}
def signature(path):
    lines=path.read_text().splitlines()
    decl=next(l for l in lines if l.lower().startswith(".subckt ")).split()[2:]
    units=[l for l in lines if l.strip() and l[0] not in ".*+"]
    return sorted(decl),units

reports=[]
for name in tops:
    Path(name+".ref.spice").write_bytes(circuits[name])
    lfs=[(name+".layout.spice",name),(name+".ref.spice",name)]
    log=name+".compare.log"
    with open(name+".stdout","w") as fh:
        subprocess.run(["netgen","-batch","lvs",*[" ".join(z) for z in lfs],str(setup),log,"-json"],stdout=fh,stderr=subprocess.STDOUT,check=True)
    details=json.loads(Path(name+".compare.json").read_text())
    item=details[-1]
    keys=("badnets","badelements","properties")
    errors={k:len(it) for k in keys if (it:=item.get(k,[]))}
    pinmatch=item.get("pins",[False,True])[0]==item.get("pins",[False,True])[1]
    if not pinmatch: errors["pin_match"]=False
    text=Path(log).read_text()
    top_match="Circuits match uniquely." in text
    bad="Netlists do not match" in text
    dcounts=item.get("devices",[[],[]])
    rec=dict(master=name,nets=item.get("nets"),pinmatch=pinmatch,unique=top_match,
             mismatch=bad,devices=dcounts[0],errors=errors)
    layout_ports, layout_devices=signature(Path(name+".layout.spice"))
    ref_ports, ref_devices=signature(Path(name+".ref.spice"))
    same_ports=(layout_ports==ref_ports and len(layout_ports)==len(set(layout_ports)))
    empty=not layout_devices and not ref_devices
    keyed = not any(rec["errors"]) and not rec["mismatch"] and same_ports
    if empty:
        passing = keyed and "Cell pin lists are equivalent" in text
        disposition = "port-only physical cell" if passing else "FAIL"
    else:
        passing = keyed and bool(layout_devices) and bool(ref_devices) and top_match and bool(item.get("nets")) and dict(dcounts[0])==dict(dcounts[1])
        disposition = "transistors and parameters match" if passing else "FAIL"
    rec.update(passed=passing,disposition=disposition,full_named_ports=layout_ports,
               raw_extracted_instances=len(layout_devices),raw_reference_instances=len(ref_devices))
    reports.append(rec)
    with gzip.open(out/(name+".comparison.json.gz"),"wt") as gz: json.dump(details,gz)
    with gzip.open(out/(name+".comparison.log.gz"),"wt") as gz: gz.write(text)
    print(name,disposition,rec["nets"],rec["errors"],flush=True)
(out/"leaf-verdicts.json").write_text(json.dumps(reports,indent=2)+"\n")


assert all(r["passed"] for r in reports), [r["master"] for r in reports if not r["passed"]]
