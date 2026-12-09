"""Announce an extension snapshot only after the following round has started."""

import os
from pathlib import Path
import re
import sys
import time

first, parent = map(int, sys.argv[1:])
work = Path("/closure")
log = work / "extension.log"
last = -1
while True:
    if log.exists():
        text = log.read_text(errors="replace")
        parts = re.split(r"Start (\d+)(?:st|nd|rd|th) optimization iteration", text)
        for i in range(1, len(parts) - 2, 2):
            number = int(parts[i])
            if number <= last:
                continue
            marker = re.search(r"\[INFO DRT-0199\]\s+Number of violations = (\d+)", parts[i + 1])
            odb = work / "extension" / "snapshots" / f"drt_iter{number}.odb"
            if marker and odb.is_file():
                print(f"EXTENSION_SAVED {first + number} {marker[1]} {number}", flush=True)
                last = number
        if "EXTENSION_RESULT " in text:
            break
    try:
        os.kill(parent, 0)
    except ProcessLookupError:
        break
    time.sleep(2)
