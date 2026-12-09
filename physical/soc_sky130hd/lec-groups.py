"""Generate EQY collect rules. All automatically matched points remain proof obligations."""
import re
import sys
from pathlib import Path

def natural(name):
    return tuple((1, int(part)) if part.isdigit() else (0, part)
                 for part in re.split(r"(\d+)", name))

def groups(path, size=96):
    found = set()
    for line in Path(path).read_text(encoding="utf8").splitlines():
        words = line.split()
        if words and words[0] == "morphcore_soc" and len(words) == 3:
            found.add(words[1])
    if not found:
        raise ValueError("No MorphCore points in the grouping seed")
    ordered = sorted(found, key=natural)
    print("solo *")
    for offset in range(0, len(ordered), size):
        names = [re.escape(name).replace("/", r"\/") for name in ordered[offset:offset+size]]
        print("group /^(?:" + "|".join(names) + ")$/")

if __name__ == "__main__":
    groups(sys.argv[1])
