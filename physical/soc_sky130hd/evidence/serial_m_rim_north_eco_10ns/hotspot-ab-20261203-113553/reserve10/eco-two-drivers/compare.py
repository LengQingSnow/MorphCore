"""Verify comparable reports, calculate each affected check, and identify changed guide segments."""
import hashlib
import json
import re
import sys
from pathlib import Path

from net_lengths import read

base = Path(__file__).resolve().parent
trial = base / sys.argv[1]
baseline = base.parent
assert (trial / "exit.txt").read_text().strip() == "0"
log = (trial / "route.log").read_text()
assert "LOCAL_ECO_COMPLETE" in log
before = trial / "before"
after = trial / "after"
def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
assert digest(before / "slew-cap.rpt") == digest(baseline / "slew-cap.rpt")

def violations(path):
    out = {}
    for line in path.read_text().splitlines():
        line = line.strip()
        if line in {"max slew", "max capacitance"}:
            current = out.setdefault(line, {})
        if line.endswith("(VIOLATED)"):
            pin, limit, actual, slack, _ = line.split()
            assert pin not in current
            current[pin] = {"limit": float(limit), "actual": float(actual), "slack": float(slack)}
    return out

def shapes(path):
    nets = {}
    with path.open() as src:
        for raw in src:
            line = raw.strip()
            if line == "(":
                pieces = set()
            elif line == ")":
                nets[name] = hashlib.sha256("\n".join(sorted(pieces)).encode()).digest()
            elif " " in line:
                ax, ay, la, bx, by, lb = line.split()
                pieces.add(" ".join(sorted((",".join((ax,ay,la)), ",".join((bx,by,lb))))))
            elif line:
                name = line
    return nets

def metrics(section):
    return {f"{kind}_{sense}_ns": float(val) for kind, sense, val in re.findall(r"^(worst slack|tns) (max|min) ([0-9.-]+)$", section, re.M)}

pre = violations(before / "slew-cap.rpt")
post = violations(after / "slew-cap.rpt")
changes = {}
for k in pre:
    a,b = set(pre[k]),set(post.get(k,{}))
    changes[k] = {"before": len(a), "after": len(b), "cleared": sorted(a-b), "new": sorted(b-a), "worst_before": min(pre[k].items(),key=lambda p:p[1]["slack"]), "worst_after": min(post[k].items(),key=lambda p:p[1]["slack"]) if b else None}

orig = shapes(baseline / "segments.txt")
eco = shapes(trial / "segments.txt")
assert orig.keys() == eco.keys()
diff = sorted(n for n in orig if orig[n] != eco[n])
sync = log.split("STAGE before",1)[1].split("STAGE after",1)
result = {"baseline_sha256": digest(before / "slew-cap.rpt"), "violations": changes,
    "timing_before": metrics(sync[0]), "timing_after": metrics(sync[1]),
    "net_count":len(orig), "changed_segment_nets":diff,
    "net_lengths_before": read(baseline / "segments.txt"), "net_lengths_after": read(trial / "segments.txt")}
print(json.dumps(result, indent=2))
