from pathlib import Path
import struct
import sys

source, dest = map(Path, sys.argv[1:])
raw = source.read_bytes()
if not 0 < len(raw) <= 4096:
    raise SystemExit(f'{source} is {len(raw)} bytes; expected 1..4096')
words = struct.iter_unpack('<I', raw.ljust(4096, b'\0'))
dest.write_text(''.join(f'{word:08x}\n' for word, in words))
