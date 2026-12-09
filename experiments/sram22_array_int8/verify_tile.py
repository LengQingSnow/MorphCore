#!/usr/bin/env python3
"""Compare the observed INT8 SRAM pilot tile with the project Python model."""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "models"))
from golden_model import int8_product

words = (0xFC03FE01, 0x08F90605, 0x04FF02FD, 0xFB0107FE)
text = Path(sys.argv[1]).read_text(encoding="utf-8")
tiles = re.findall(r"(?m)^MORPHCORE_SRAM_TILE=([0-9a-fA-F]{192})\s*$", text)
if len(tiles) != 1 or "MORPHCORE_SRAM_E2E_PASSED" not in text:
    raise SystemExit("Expected exactly one complete tile and its pass marker")
observed = int(tiles[0], 16)
for row in range(4):
    results = []
    for col in range(4):
        want = sum(
            int8_product((words[2 * k] >> (8 * row)) & 0xff,
                         (words[2 * k + 1] >> (8 * col)) & 0xff)
            for k in range(2)
        )
        raw = (observed >> (48 * (4 * row + col))) & ((1 << 48) - 1)
        got = raw - (1 << 48) if raw & (1 << 47) else raw
        if got != want:
            raise SystemExit(f"C[{row},{col}]: expected {want}, observed {got}")
        results.append(got)
    print(" ".join(f"{value:4d}" for value in results))
print("MORPHCORE_SRAM_PYTHON_PASSED 16/16")
