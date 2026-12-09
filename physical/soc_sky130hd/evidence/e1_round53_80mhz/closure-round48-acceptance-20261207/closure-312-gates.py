"""Read the actual integrated 3.12 reports and write a pass/fail/pending scoreboard."""

import argparse
import json
from pathlib import Path
import re


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("candidate",type=Path)
    p.add_argument("--output",type=Path)
    a=p.parse_args()
    d=a.candidate
    table={}

    def report(name):
        path=d/name
        return path.read_text(errors="replace") if path.exists() else ""

    def found(expr,data,convert=float):
        match=re.search(expr,data,re.M)
        return convert(match[1]) if match else None

    def gate(g,value,check):
        table[g]={"status":"pending" if value is None else ("pass" if check(value) else "fail"),
                  "value":value}

    def obj(name):
        try: return json.loads(report(name))
        except json.JSONDecodeError: return None

    route=report("router-result.txt")
    gate("router DRC", found(r"DRC=(\d+)",route,int), lambda x: x==0)
    gate("router connectivity",found(r"CONNECTED=(\d+)",route,int),lambda x:x==1)
    drc=obj("full-drc.json")
    gate("independent full DRC",drc["total"] if drc else None,lambda x:x==0)
    audit=report("audit.log")
    archived="FILL_AUDIT_FINISHED" in audit
    spef=report("sta-spef.log")
    fresh_sta="SPEF_STA_DONE" in spef
    timing=spef if fresh_sta else audit
    for label,pattern,cmp in (
        ("setup WNS, ns",r"^worst slack max (-?\d+\.\d+)$",lambda x:x>=0),
        ("setup TNS, ns",r"^tns max (-?\d+\.\d+)$",lambda x:x==0),
        ("hold WNS, ns",r"^worst slack min (-?\d+\.\d+)$",lambda x:x>=0),
        ("hold TNS, ns",r"^tns min (-?\d+\.\d+)$",lambda x:x==0),
    ):
        gate(label,found(pattern,timing) if fresh_sta or archived else None,cmp)
    gate("power rail VDD", found(r"^FILL_POWER VDD (\d+)$",audit,int), lambda x:x==1)
    gate("power rail VSS", found(r"^FILL_POWER VSS (\d+)$",audit,int), lambda x:x==1)
    gate("antenna affected nets",found(r"ANT-0002\] Found (\d+) net violations",audit,int),lambda x:x==0)
    signal=d/("sta-slew-cap-violators.rpt" if fresh_sta else "slew-cap-violators.rpt")
    checks=d/("sta-check-setup.rpt" if fresh_sta else "check-setup.rpt")
    sta_complete=fresh_sta or archived
    gate("slew/cap violations",signal.read_text(errors="replace").count("(VIOLATED)") if sta_complete and signal.exists() else None,lambda x:x==0)
    gate("unconstrained setup diagnostics",checks.stat().st_size if sta_complete and checks.exists() else None,lambda x:x==0)
    cec=obj("result.json")
    gate("routed CEC",cec["equivalent"] if cec else None, bool)
    lvs=obj("wire-partition.json")
    names=("missing_cells","unexpected_cells","missing_or_ambiguous_terminals","extra_named_pins",
           "opens","shorts","unexpectedly_connected","top_devices_outside_qualified_cells")
    if lvs:
        summary={n:(len(lvs[n]) if isinstance(lvs[n],(dict,list)) else lvs[n]) for n in names}
    else:
        summary=None
    gate("hierarchical top connectivity",summary,lambda x:not any(x.values()))
    leaves=obj("qualified-leaves/leaf-verdicts.json")
    embedded=obj("qualified-leaves/embedded-master.json")
    leaves_marker=report("qualified-leaves/passed.txt")
    gate("qualified physical cell libraries",len(leaves) if leaves and embedded and leaves_marker.strip()=="PASS" else None,lambda n:n>0)
    result={"passed":all(s["status"]=="pass" for s in table.values()),"checks":table}
    path=a.output or d/"acceptance-gates.json"
    path.write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps({k:v["status"] for k,v in table.items()},indent=2))


if __name__=="__main__":
    main()
