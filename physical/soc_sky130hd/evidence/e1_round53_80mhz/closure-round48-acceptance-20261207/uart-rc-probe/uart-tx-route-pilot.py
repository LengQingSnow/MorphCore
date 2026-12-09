"""Merge the two overlapping same-track DEF segments for uart_tx_o."""

from pathlib import Path
import sys


source, dest = map(Path, sys.argv[1:])
original = b"      + ROUTED met2 ( 888030 340 0 ) ( * 11390 )\n"
overlap = b"      NEW met2 ( 888030 120 ) ( * 540 0 ) ;\n"
joined = b"      + ROUTED met2 ( 888030 120 ) ( * 11390 )\n"

begin = b"    - uart_tx_o ( PIN uart_tx_o ) ( output13314 X ) + USE SIGNAL\n"
data = source.read_bytes()
assert data.count(begin) == 1
start = data.index(begin)
end = data.index(b" ;\n", start) + len(b" ;\n")
route = data[start:end]
assert route.count(original) == 1 and route.endswith(overlap)
fixed = route.replace(original, joined).removesuffix(b"\n" + overlap) + b" ;\n"
dest.write_bytes(data[:start] + fixed + data[end:])
