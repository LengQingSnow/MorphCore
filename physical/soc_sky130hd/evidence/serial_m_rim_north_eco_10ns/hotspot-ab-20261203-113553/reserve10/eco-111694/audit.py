"""Audit a single-net ECO against the accepted 10% two-driver checkpoint."""
import csv
import hashlib
import json
import re
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
prior = here.parent / "eco-two-drivers" / "trial2"
trial = here / sys.argv[1]
sys.path.insert(0, str(prior.parent))
import net_lengths
net_lengths.targets = {"_055288_"}

def hashfile(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def signatures(path):
    nets = {}
    with path.open() as f:
        for raw in f:
            line = raw.strip()
            if line == "(":
                rows = set()
            elif line == ")":
                assert name not in nets
                nets[name] = hashlib.sha256("\n".join(sorted(rows)).encode()).digest()
            elif " " in line:
                ax, ay, la, bx, by, lb = line.split()
                rows.add(" ".join(sorted((",".join((ax,ay,la)), ",".join((bx,by,lb))))))
            elif line:
                name = line
    return nets

def drvs(path):
    buckets = {}
    for line in path.read_text().splitlines():
        if line.strip() in {"max slew", "max capacitance"}:
            bucket = buckets.setdefault(line.strip(), {})
        if line.endswith("(VIOLATED)"):
            pin, limit, actual, slack, _ = line.split()
            assert pin not in bucket
            bucket[pin] = float(slack)
    return buckets

def metrics(text):
    return {k+" "+s: float(v) for k,s,v in re.findall(r"^(worst slack|tns) (max|min) ([.\d-]+)$", text, re.M)}

def congestion(text):
    return [tuple(map(int,(a,b,c))) for a,b,c in re.findall(r"^Total\s+(\d+)\s+(\d+)\s+[\d.]+%\s+\d+\s*/\s*\d+\s*/\s*(\d+)",text,re.M)][-1]

def met5(path):
    with path.open() as f:
        grid = {(r['x_dbu'],r['y_dbu']):(float(r['usage']),float(r['capacity'])) for r in csv.DictReader(f,delimiter="\t") if r["layer"]=="met5"}
    return grid

assert (trial / "exit.txt").read_text().strip()=="0"
log = (trial / "route.log").read_text()
assert "LOCAL_ECO_COMPLETE" in log and "VERIFIED_PARENT_REPORTS" in log
a = signatures(prior/"segments.txt")
b = signatures(trial/"segments.txt")
assert a.keys()==b.keys()
nets_changed=sorted(n for n in a if a[n]!=b[n])
bef,aft=log.split("STAGE before",1)[1].split("STAGE after",1)
before,after=drvs(prior/"after/slew-cap.rpt"),drvs(trial/"after/slew-cap.rpt")
checks = {}
for k,pre in before.items():
    post = after.get(k,{})
    checks[k] = dict(before=len(pre),after=len(post),cleared=sorted(pre.keys()-post),new=sorted(post.keys()-pre),worst_before=min(pre.items(),key=lambda x:x[1]),worst_after=min(post.items(),key=lambda x:x[1]) if post else None)
g0,g1=met5(prior/"hotspot-grid.tsv"),met5(trial/"hotspot-grid.tsv")
assert g0.keys()==g1.keys()
out={"parent_odb_sha256":hashfile(prior/"guides.odb"),"parent_segments_sha256":hashfile(prior/"segments.txt"),
     "matched_parent_reports":{name:hashfile(trial/"before"/name)==hashfile(prior/"after"/name) for name in ("worst-setup.rpt","worst-hold.rpt","slew-cap.rpt")},
     "net_count":len(a),"changed_segment_nets":nets_changed, "violations":checks, "timing_before_ns":metrics(bef),"timing_after_ns":metrics(aft),
     "congestion_before_capacity_demand_overflow":congestion((prior/"route.log").read_text()),
     "congestion_after_capacity_demand_overflow":congestion(log),
     "met5_full_before_after":[sum(v>=c>0 for v,c in g.values()) for g in (g0,g1)],
     "met5_samples":len(g0),"met5_changed_bins":sum(g0[pos]!=g1[pos] for pos in g0),
     "lengths_before":net_lengths.read(prior/"segments.txt"), "lengths_after":net_lengths.read(trial/"segments.txt"),
     "target_checks_after":(trial/"after/target.limits").read_text().strip()}
assert all(out["matched_parent_reports"].values())
assert out["congestion_after_capacity_demand_overflow"][1]>0
print(json.dumps(out,indent=2))
