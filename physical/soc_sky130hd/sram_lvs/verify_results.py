"""Accept only a unique circuit match with no device-property errors and verified fault controls."""
import gzip
import hashlib
import json
from pathlib import Path

out=Path(__file__).resolve().parent/"results"
def report(tag):
    return json.load(gzip.open(out/(tag+"-comparison.json.gz"),"rt"))[-1]
def issues(record):
    return {k:len(record.get(k,[])) for k in ("badnets","badelements","properties")}
def pins(record):
    a,b=record["pins"]
    return a==b and len(a)==len(set(a))==82
first,mask,strap,short,final,width=map(report,("flat","mask-flat","physical","shorted","final","wrong-width"))
assert first["nets"]==[19960,19572] and mask["nets"]==[19572,19572]
assert mask["badnets"] and mask["badelements"] and pins(strap)
assert issues(strap)==dict(badnets=0,badelements=0,properties=352)
assert issues(final)==dict(badnets=0,badelements=0,properties=0)
assert pins(final) and final["nets"]==[19572,19572]
assert dict(final["devices"][0])==dict(final["devices"][1])
assert sum(dict(final["devices"][0]).values())==74092
assert short["badnets"] and not pins(short)
assert pins(width) and issues(width)==dict(badnets=0,badelements=0,properties=32),issues(width)
for actual,reference in width["properties"]:
    assert "SWOP" in reference[0].upper() and actual[1]==[["w","2.0"]] and reference[1]==[["w","1.5"]],(actual,reference)
xor=json.loads((out/"preflatten-xor.json").read_text())
assert len(xor)==40 and sum(r["actual_top_text"] for r in xor)==1480
assert all(not r["xor_area_dbu2"] and not r["mismatched_top_text"] for r in xor)
gate=json.loads((out/"strap-gate-audit.json").read_text())
assert gate["all_four_masks_covering_gate"]==gate["gate_samples"]==569
finger=json.loads((out/"fingers-audit.json").read_text())
result=dict(result="PASS using documented physical reference normalization",external_pins=82,
    matched_nets=19572,merged_devices=74092,classes=dict(final["devices"][0]),
    normalized=issues(final),vendor_after_pmos_alias=issues(mask),
    negative_control_clock_to_we=issues(short),negative_control_one_finger_narrowed=issues(width),
    corrected_reference_sha256=finger["physical_reference_sha256"])
(out/"verdict.json").write_text(json.dumps(result,indent=2)+"\n")
print(json.dumps(result,indent=2))
