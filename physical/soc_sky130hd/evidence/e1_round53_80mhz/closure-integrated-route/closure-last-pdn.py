"""Resolve the final bank-4 pair by sliding only its upper left via by 0.25 µm."""

import json
from pathlib import Path
import sys


src, dest = map(Path, sys.argv[1:])
changes = {
    "NEW met4 1180 + SHAPE DRCFILL ( 1524360 50915 ) ( 1524360 52445 )":
        "NEW met4 400 + SHAPE DRCFILL ( 1524360 50915 ) ( 1524360 52445 )",
    "NEW met4 0 + SHAPE STRIPE ( 1524360 51680 ) via5_6_320_1600_1_1_1600_1600":
        "NEW met4 0 + SHAPE STRIPE ( 1524110 51680 ) via5_6_320_1600_1_1_1600_1600",
}
dest.mkdir()
applied = {}
with src.open(encoding="ascii") as old, (dest/"soc-pdn.def").open("w", encoding="ascii", newline="\n") as new:
    for n,line in enumerate(old,1):
        marker=line.strip()
        if marker in changes:
            assert marker not in applied
            applied[marker]=n
            line=line.replace(marker,changes[marker],1)
        new.write(line)
assert set(applied)==set(changes)
(dest/"batch-pdn.json").write_text(json.dumps({"bank":4,"rail":"VSS","y_dbu":51680,
    "edits":[dict(line=n,before=s,after=changes[s]) for s,n in applied.items()]},indent=2)+"\n")
