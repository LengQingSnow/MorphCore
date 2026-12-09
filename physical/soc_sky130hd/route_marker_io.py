"""Read exact TritonRoute markers and retain source-object multiplicity."""
import re
from collections import Counter
from decimal import Decimal
from hashlib import sha256

RECORD = re.compile(
    r"^violation type: (?P<rule>[^\n]+)\n\s*srcs:\s*(?P<sources>[^\n]*)\n"
    r"\s*bbox = \(([-\d.]+), ([-\d.]+)\) - \(([-\d.]+), ([-\d.]+)\) on Layer (\S+)", re.M
)
SCALE = 10000  # The reports print a precision of 0.0001 micrometre.


def load_report(path):
    text = path.read_bytes()
    data = text.decode().replace("\r", "")
    counts = Counter()
    for m in RECORD.finditer(data):
        rule = m["rule"].strip()
        sources = tuple(sorted(m["sources"].split()))
        bbox = tuple(int(Decimal(k) * SCALE) for k in m.groups()[2:6])
        counts[(rule, m[7], sources, bbox)] += 1
    if sum(counts.values()) != data.count("violation type: "):
        raise ValueError(f"Incomplete marker parse in {path}")
    return counts, sha256(text).hexdigest()


def grid(bbox):
    x0, y0, x1, y1 = bbox
    step = SCALE * 100
    return (x0+x1)//(2*step)*100, (y0+y1)//(2*step)*100


