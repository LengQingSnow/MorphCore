"""Compare route guides in the 200 x 200 um region using per-net geometry unions."""
import argparse
import hashlib
import json
from collections import Counter, defaultdict
from pathlib import Path

REGION = (1000000, 500000, 1200000, 700000)
DBU = 1000


def intersect(rect, region):
    x0, y0, x1, y1 = rect
    u0, v0, u1, v1 = region
    clip = max(u0,x0), max(v0,y0), min(u1,x1), min(v1,y1)
    return clip if clip[0] < clip[2] and clip[1] < clip[3] else None


def area(rects):
    cuts = sorted({x for r in rects for x in (r[0],r[2])})
    total = 0
    for left, right in zip(cuts, cuts[1:]):
        end = -1
        for lo,hi in sorted((b,d) for a,b,c,d in rects if a<=left and right<=c):
            if hi > end:
                total += (right-left) * (hi-max(lo,end))
                end = hi
    return total


def parse_guides(path):
    fingerprints = {}
    areas, nets = Counter(), Counter()
    with path.open() as stream:
        for line in stream:
            fields = line.split()
            if not fields:
                continue
            if len(fields)==5:
                rect = tuple(map(int,fields[:4]))
                layer = fields[4]
                rectangles.add((*rect,layer))
                clip = intersect(rect,REGION)
                if clip: local[layer].add(clip)
            elif fields[0]=='(':
                rectangles = set(); local = defaultdict(set)
            elif fields[0]==')':
                assert name not in fingerprints
                fingerprints[name] = hashlib.sha256(repr(sorted(rectangles)).encode()).digest()
                for layer, boxes in local.items():
                    nets[layer]+=1
                    areas[layer]+=area(boxes)
            else:
                name=line.strip()
    layers={k:{"nets":nets[k],"sum_per_net_union_area_um2":round(areas[k]/DBU**2,2)} for k in sorted(nets)}
    return fingerprints,layers


parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("control",type=Path); parser.add_argument("candidate",type=Path)
args=parser.parse_args()
left,stats0=parse_guides(args.control)
right,stats1=parse_guides(args.candidate)
common=left.keys() & right.keys()
print(json.dumps({"control":str(args.control),"candidate":str(args.candidate),
    "common_nets":len(common),"changed_guide_geometry":sum(left[k]!=right[k] for k in common),
    "only_control":len(left.keys()-right.keys()),"only_candidate":len(right.keys()-left.keys()),
    "region_um":[v/DBU for v in REGION],"by_layer_control":stats0,"by_layer_candidate":stats1,
    "metric":"Sum of 2D guide coverage per net clipped to the region, with overlaps within one net/layer counted once. It is not wirelength or DRC."},indent=2))
