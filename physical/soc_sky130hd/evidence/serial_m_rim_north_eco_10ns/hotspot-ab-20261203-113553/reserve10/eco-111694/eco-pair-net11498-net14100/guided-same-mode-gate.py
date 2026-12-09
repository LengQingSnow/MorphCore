"""Check the guided pilot against the identical no-edit incremental control."""
import json
import sys
from pathlib import Path

root,out=map(Path,sys.argv[1:3])
label=sys.argv[3]
sys.path.insert(0,str(root))
from route_marker_io import load_report

def load(f):
    return load_report(out/f"{f}.rpt")[0]

def target(data,pair):
    return sum(v for (rule,layer,nets,_),v in data.items()
               if (rule,layer,nets)==("Short","met1",pair))

a0,a1=load("mode3-control-after-a"),load(f"{label}-after-a")
whole0,whole1=load("mode3-control-drt"),load(f"{label}-drt")
past0,past1=load("mode3-control-after-net14100"),load(f"{label}-after-net14100")
w=json.loads((out/f"{label}-wires.json").read_text())
a_pair=("net:_032950_","net:net12490")
past_pair=("net:net11498","net:net14100")
odb=out/f"{label}-final.odb"
audit={
 "A": [sum(a0.values()),sum(a1.values())],
 "A_target_short": [target(a0,a_pair),target(a1,a_pair)],
 "whole_chip_same_routing_mode": [sum(whole0.values()),sum(whole1.values())],
 "prior_window": [sum(past0.values()),sum(past1.values())],
}
assert audit["A"][0]==116 and audit["A_target_short"][0]==27
conditions={
 "A_improved":sum(a1.values())<sum(a0.values()),
 "A_target_improved":target(a1,a_pair)<target(a0,a_pair),
 "whole_not_worse":sum(whole1.values())<=sum(whole0.values()),
 "prior_fix_unchanged":past0==past1 and target(past1,past_pair)==0 and w["net14100_wire_retained"],
 "netlist_placement_and_power_preserved":all(w["protected_sections_equal"].values()) and w["logical_net_differences"]==0,
 "no_wires_lost":w["lost_wires"]==0,
 "checkpoint_exists":odb.is_file() and odb.stat().st_size>100_000_000,
}
print(json.dumps({"accepted":all(conditions.values()),"input_odb":odb.name,
                  "checks":conditions,"drc":audit, "wires":w},indent=2))
