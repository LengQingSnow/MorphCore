"""Compare two TritonRoute marker samples without treating shared coordinates as identity."""
import argparse
import json
from collections import Counter
from pathlib import Path

from route_marker_io import load_report, grid

def project(counts, func):
    result = Counter()
    for key, n in counts.items():
        result[func(*key)] += n
    return result


def bounds(first, second):
    common = sum((first & second).values())
    old = sum(first.values())
    new = sum(second.values())
    return {"earlier": old, "later": new, "exactly_retained": common,
            "visible_only_earlier": old-common, "visible_only_later": new-common,
            "retention_fraction_of_earlier": round(common/old,5) if old else None}


def spatial_rows(a,b,retained):
    tile = lambda rule,layer,src,box: grid(box)
    pa,pb,pr = (project(c,tile) for c in (a,b,retained))
    return [{"x_um":xy[0],"y_um":xy[1],"earlier":pa[xy],"later":pb[xy],
             "exactly_retained":pr[xy],"earlier_only":pa[xy]-pr[xy],"later_only":pb[xy]-pr[xy]}
            for xy in sorted(pa.keys()|pb.keys(),key=lambda xy: (-(pa[xy]+pb[xy]),xy))[:12]]


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("earlier",type=Path)
parser.add_argument("later",type=Path)
args = parser.parse_args()
a, h1 = load_report(args.earlier)
b, h2 = load_report(args.later)
common = a & b
old_only, new_only = a-common, b-common
by_rule={}
for rule in sorted({k[0] for k in a}|{k[0] for k in b}):
    left = Counter({k:v for k,v in a.items() if k[0]==rule})
    right = Counter({k:v for k,v in b.items() if k[0]==rule})
    by_rule[rule]=bounds(left,right)
# These projected overlaps describe possible changes among otherwise unmatched markers;
# overlapping counts are descriptive, so they must not be added together.
loc = lambda rule,layer,src,box: (rule,layer,box)
netpair = lambda rule,layer,src,box: (rule,layer,src)
netpair_local = lambda rule,layer,src,box: (rule,layer,src,grid(box))
event_counts = {}
for name,func in (("same_rule_layer_box_other_sources",loc),("same_rule_layer_sources_different_box",netpair),
                  ("same_rule_layer_sources_different_box_in_same_100um_square",netpair_local)):
    event_counts[name] = sum((project(old_only,func) & project(new_only,func)).values())
groups=project(common,lambda rule,layer,src,box: (rule,layer,src))
print(json.dumps({"earlier_report":args.earlier.name,"earlier_sha256":h1,"later_report":args.later.name,
    "later_sha256":h2,"identity":["rule","layer","sorted source objects with type and multiplicity","complete bbox at 0.0001um"],
    "all_visible":bounds(a,b),"by_rule":by_rule,"unmatched_projected_overlaps":event_counts,
    "top_shared_hot_regions":spatial_rows(a,b,common),
    "most_frequent_exactly_retained_source_groups":[{"rule":k[0],"layer":k[1],"objects":k[2],"exact_count":n}
        for k,n in groups.most_common(15)],
    "sample_caveat":"Counts apply to printed records. A capped category cannot establish a global disappearance rate."
},indent=2))
