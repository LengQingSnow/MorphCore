"""Rank nearby detailed-route marker groups for the next repair batch."""
import csv
import sys
from collections import Counter, defaultdict
from pathlib import Path

root, archive, output = map(Path, sys.argv[1:])
sys.path.insert(0, str(root))
from route_marker_io import SCALE, grid, load_report

raw, digest = load_report(archive/"route_drc.rpt")
local_before, _ = load_report(output/"before-local.rpt")
local_after, _ = load_report(output/"upper-after-hotspot.rpt")
assert not local_after-local_before
removed = local_before-local_after
assert not removed-raw
marks = raw-removed

def touches(a, b, gap=0):
    return (max(a[0],b[0]) <= min(a[2],b[2])+gap
            and max(a[1],b[1]) <= min(a[3],b[3])+gap)

def classify(report):
    tiles = Counter()
    cases = defaultdict(list)
    for (rule,layer,sources,box),n in sorted(report.items()):
        tiles[grid(box)] += n
        cases[rule,layer,sources].append((box,n))
    rows = []
    for (rule,layer,sources),boxes in cases.items():
        groups = []
        for box,n in boxes:
            current = [(box,n)]
            separate = []
            for group in groups:
                if any(touches(box,other,SCALE) for other,_ in group):
                    current.extend(group)
                else:
                    separate.append(group)
            groups = separate+[current]
        for group in groups:
            bounds = tuple(f(box[i] for box,_ in group)
                           for i,f in enumerate((min,min,max,max)))
            rows.append((sum(n for _,n in group),rule,layer," ".join(sources),
                         *(v/SCALE for v in bounds),len(group)))
    return sorted(rows,key=lambda row:(-row[0],row[1:])), tiles

def write_table(name, header, rows):
    with (output/name).open("w",encoding="utf-8",newline="") as fh:
        writer=csv.writer(fh,delimiter="\t",lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)

groups, tiles = classify(marks)
assert sum(row[0] for row in groups) == sum(marks.values()) == sum(tiles.values())
write_table("batch-spatial-groups.tsv",
            ("markers","rule","layer","sources","xmin_um","ymin_um","xmax_um","ymax_um","distinct_bboxes"),
            groups)
write_table("batch-100um-cells.tsv",("x0_um","y0_um","markers"),
            ((x,y,n) for (x,y),n in tiles.most_common()))
print("Baseline SHA256:",digest)
print("Original markers:",sum(raw.values()))
print("Confirmed removed in previous window:",sum(removed.values()))
print("Priority list records:",sum(marks.values()))
print("All spatial groups:",len(groups))
print("met1/met2 short clusters:",
      sum(rule=="Short" and layer in {"met1","met2"} for _,rule,layer,*_ in groups))
for name,bbox in (("a",(12448000,7214000,12494000,7231000)),
                  ("b",(12460000,7080000,12490000,7100000))):
    expected=Counter({k:n for k,n in raw.items() if touches(k[-1],bbox)})
    current,_=load_report(output/f"batch-pilot-{name}.rpt")
    assert expected==current
    print(f"Pilot {name}: exact replay of {sum(current.values())} markers")
print("BATCH_INVENTORY_COMPLETE")
