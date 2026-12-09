"""Compare two frozen-placement SKY130HD GRT experiments. Distances are in micrometres."""
import csv
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

root = Path(__file__).resolve().parent
layers = ["met1", "met2", "met3", "met4", "met5"]
x0, y0, x1, y1 = 1000000, 500000, 1200000, 700000
dbu_per_um = 1000

def read_segments(path):
    per_net = {}
    via_sites = Counter()
    for line in path.open():
        fields = line.split()
        if not fields:
            continue
        if len(fields) == 1:
            if fields[0] == "(":
                runs = defaultdict(list)
                vias = set()
            elif fields[0] == ")":
                lengths = Counter()
                for (layer, axis, fixed), intervals in runs.items():
                    end = -1
                    for lo, hi in sorted(intervals):
                        lengths[layer] += max(0, hi - max(end, lo))
                        end = max(end, hi)
                if name in per_net:
                    raise ValueError(f"duplicate net {name}")
                per_net[name] = lengths
                for a,b,x,y in vias:
                    via_sites[a+"/"+b] += 1
            else:
                name = fields[0]
            continue
        ax, ay, la, bx, by, lb = fields
        ax, ay, bx, by = map(int, (ax, ay, bx, by))
        if la != lb:
            if (ax,ay) != (bx,by):
                raise ValueError("non-vertical layer change")
            if x0 <= ax < x1 and y0 <= ay < y1:
                a, b = sorted((la, lb))
                vias.add((a,b,ax,ay))
        elif ax == bx and ay == by:
            continue
        elif ay == by:
            lo, hi = max(x0, min(ax,bx)), min(x1, max(ax,bx))
            if y0 <= ay < y1 and lo < hi:
                runs[(la,"h",ay)].append((lo,hi))
        elif ax == bx:
            lo, hi = max(y0, min(ay,by)), min(y1, max(ay,by))
            if x0 <= ax < x1 and lo < hi:
                runs[(la,"v",ax)].append((lo,hi))
        else:
            raise ValueError("non-Manhattan segment")
    return per_net, dict(via_sites)

def read_grid(path):
    accum = defaultdict(Counter)
    with path.open() as f:
        for row in csv.DictReader(f, delimiter="\t"):
            cap, used = float(row["capacity"]), float(row["usage"])
            stats = accum[row["layer"]]
            stats["samples"] += 1
            stats["usage"] += used
            stats["capacity"] += cap
            stats["overflow"] += max(0, used-cap)
            stats["full_nonempty"] += int(cap > 0 and used >= cap)
    return dict(accum)

def read_drv(path):
    info = {}
    for line in path.read_text().splitlines():
        if line.strip() in ("max slew", "max capacitance"):
            group = info.setdefault(line.strip(), {"pins":0, "worst_slack":None})
        if line.endswith("(VIOLATED)"):
            pin, limit, value, slack, _ = line.split()
            group["pins"] += 1
            if group["worst_slack"] is None or float(slack) < group["worst_slack"]:
                group.update(worst_slack=float(slack), worst_pin=pin)
    return info

def read_flow(folder):
    assert (folder/"route.exit").read_text().strip()=="0"
    log=(folder/"route.log").read_text()
    assert "AB_MEASUREMENTS_FINISHED" in log and "GRID_WRITTEN 1000" in log
    def extract(expr):
        return re.findall(expr, log, re.M)[-1]
    cap, used, percent, h, v, overflow = extract(r"^Total\s+(\d+)\s+(\d+)\s+([\d.]+)%\s+(\d+)\s*/\s*(\d+)\s*/\s*(\d+)")
    return {
        "frozen_instances":int(extract(r"FROZEN_INSTANCE_CHECK (\d+) unchanged")),
        "global_capacity":int(cap),"global_demand":int(used),"global_usage_pct":float(percent),
        "max_horizontal_overflow":int(h),"max_vertical_overflow":int(v),"total_overflow":int(overflow),
        "global_wirelength_um":int(extract(r"Total wirelength: (\d+) um")),
        "routed_nets":int(extract(r"Routed nets: (\d+)")),
        "setup_ws_ns":float(extract(r"^worst slack max (-?[.\d]+)")),
        "hold_ws_ns":float(extract(r"^worst slack min (-?[.\d]+)")),
        "setup_tns_ns":float(extract(r"^tns max (-?[.\d]+)")),
        "hold_tns_ns":float(extract(r"^tns min (-?[.\d]+)")),
        "electrical":read_drv(folder/"slew-cap.rpt"),
        "hotspot_grid":read_grid(folder/"hotspot-grid.tsv"),
    }

def local_length(length, subset):
    return sum(length[layer] for layer in subset)

summary = {"hotspot_xyxy_um":[1000,500,1200,700], "dbu_per_um":dbu_per_um}
lengths = []
for case in ("control","reserve20"):
    folder=root/case
    data=read_flow(folder)
    nets,vias=read_segments(folder/"segments.txt")
    data["segment_file_nets"]=len(nets)
    data["hotspot_layer_change_sites"]=vias
    data["hotspot_segment_length_um"]={k:sum(n[k] for n in nets.values())/dbu_per_um for k in layers}
    data["hotspot_nets_with_positive_length"]={k:sum(n[k]>0 for n in nets.values()) for k in layers}
    summary[case]=data
    lengths.append(nets)
a,b=lengths
assert set(a)==set(b)
assert (root/"control"/"inputs.sha256").read_bytes()==(root/"reserve20"/"inputs.sha256").read_bytes()
change=Counter()
for net in a:
    low_change=local_length(b[net],layers[:2])-local_length(a[net],layers[:2])
    upper_change=local_length(b[net],layers[2:])-local_length(a[net],layers[2:])
    if upper_change > 0:
        change["gained_upper_length"] += 1
        if low_change < 0:
            change["gained_upper_and_lost_low_length"] += 1
    elif upper_change < 0:
        change["lost_upper_length"] += 1
summary["per_net_change_in_hotspot"]=dict(change)
print(json.dumps(summary, indent=2, ensure_ascii=False))
