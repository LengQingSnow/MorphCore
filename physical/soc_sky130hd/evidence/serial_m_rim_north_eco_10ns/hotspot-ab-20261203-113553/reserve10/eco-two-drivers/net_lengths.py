"""Length of the union of Manhattan guide centerlines per target net, in microns."""
import json
import sys
from collections import defaultdict
from pathlib import Path

targets = {"_047259_", "_032020_"}
hotspot = (1000000, 500000, 1200000, 700000)

def summarize(runs):
    layers = defaultdict(float)
    inside = 0.0
    for (metal, horizontal, fixed), ranges in runs.items():
        edge = -1
        for start, stop in sorted(ranges):
            start = max(start, edge)
            edge = max(edge, stop)
            if stop <= start:
                continue
            layers[metal] += (stop-start)/1000
            x0, y0, x1, y1 = hotspot
            if horizontal and y0 <= fixed < y1:
                inside += max(0, min(stop,x1)-max(start,x0))/1000
            if not horizontal and x0 <= fixed < x1:
                inside += max(0, min(stop,y1)-max(start,y0))/1000
    return {"length_um": round(sum(layers.values()), 3), "by_layer_um": {k: round(v, 3) for k,v in sorted(layers.items())}, "in_hotspot_um": round(inside, 3)}

def read(path):
    current = None
    result = {}
    with path.open() as f:
        for line in f:
            line = line.strip()
            if line in targets:
                current = line
                runs = defaultdict(list)
            elif current and line == ")":
                result[current] = summarize(runs)
                current = None
            elif current and line != "(":
                ax,ay,la,bx,by,lb = line.split()
                if la != lb:
                    continue
                ax,ay,bx,by = map(int,(ax,ay,bx,by))
                assert ax == bx or ay == by
                horizontal = ay == by
                fixed = ay if horizontal else ax
                p,q = (ax,bx) if horizontal else (ay,by)
                runs[la,horizontal,fixed].append((min(p,q),max(p,q)))
    assert result.keys() == targets
    return result

if __name__ == "__main__":
    for filename in sys.argv[1:]:
        print(filename, json.dumps(read(Path(filename)),sort_keys=True))
