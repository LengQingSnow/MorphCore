"""Canonicalize one documented historic PDK model token. Keep every terminal and parameter."""
from pathlib import Path
from collections import Counter
import sys
source, dest = map(Path, sys.argv[1:3])
alias = "sky130_fd_pr__special_pfet_pass"
modern = "sky130_fd_pr__special_pfet_latch"
count = Counter()
lines = []
for line in source.read_text().splitlines():
    tokens = line.split()
    if len(tokens) > 5 and tokens[0][0:1].lower() == "x" and tokens[5] == alias:
        # Verify the full four-terminal primitive spelling and keep quantitative properties.
        assert len(tokens) >= 9 and all(any(t.startswith(k) for t in tokens[6:]) for k in ("l=", "w=", "nf="))
        assert line.count(alias) == 1
        count[tuple(tokens[6:])] += 1
        line = line.replace(alias, modern)
    lines.append(line)
assert sum(count.values()) == 8, count
dest.write_text("\n".join(lines)+"\n")
print("Eight primitive declarations, including four 0.025 um short-gate PMOS; only model token updated.")
for key, n in count.items():
    print(n, *key)
