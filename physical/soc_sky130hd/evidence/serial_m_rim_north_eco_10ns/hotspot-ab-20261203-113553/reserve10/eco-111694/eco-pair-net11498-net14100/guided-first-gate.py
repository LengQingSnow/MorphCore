"""Evaluate the first guided pass against the unmodified candidate."""
import json
import sys
from pathlib import Path

sys.path.insert(0,sys.argv[1])
from route_marker_io import load_report

out=Path(sys.argv[2])
probe=sys.argv[3]
results={}
for n in ("a","net14100"):
    old=load_report(out/f"baseline-{n}.rpt")[0]
    new=load_report(out/f"{probe}-{n}.rpt")[0]
    row={"before":sum(old.values()),"after":sum(new.values()),"changed_new":sum((new-old).values())}
    if n!="full":
        rule=("net:_032950_","net:net12490") if n=="a" else ("net:net11498","net:net14100")
        for key,marks in (("target_before",old),("target_after",new)):
            row[key]=sum(k for (typ,layer,net,_),k in marks.items() if (typ,layer,net)==("Short","met1",rule))
    results[n]=row
old=load_report(out.parent.parent/"checkpoint-drt15-20261203"/"route_drc.rpt")[0]
p_before=load_report(out.parent/"before-local.rpt")[0]
p_after=load_report(out.parent/"upper-after-hotspot.rpt")[0]
p_removed=p_before-p_after
assert not p_removed-old and not p_after-p_before
baseline_full=sum((old-p_removed).values())
ready=out/"steps"/"round-1.ready"
iteration,count,snapshot=ready.read_text().split()
assert iteration=="1" and Path(snapshot).name==probe
results["full"]={"reference":baseline_full,"after":int(count),"reference_kind":"round15 markers minus audited local changes"}
wires=json.loads((out/f"{probe}-wires.json").read_text())
assert results["a"]["before"]==116 and results["a"]["target_before"]==27
assert results["net14100"]["target_before"]==0
assert "ROUTED 1" in (out/f"{probe}-audit.log").read_text()
checks={
    "hotspot_drc_reduced":results["a"]["after"] < results["a"]["before"],
    "target_shorts_reduced":results["a"]["target_after"] < results["a"]["target_before"],
    "overall_drc_not_worse":results["full"]["after"] <= results["full"]["reference"],
    "prior_short_not_reintroduced":results["net14100"]["target_after"]==0,
    "prior_bypass_retained":wires["net14100_wire_retained"],
    "netlist_and_physical_placements_retained":not wires["logical_net_differences"] and all(wires["protected_sections_equal"].values()),
    "no_routed_net_lost":not wires["lost_wires"],
}
print(json.dumps({"checks":checks,"drc":results,"wires":wires,
                  "accepted":all(checks.values())},indent=2))
