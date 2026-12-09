#!/usr/bin/env python3
"""Compare the two streamed NPU tiles with a single 4x8 matrix product."""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "models"))
from golden_model import int8_product


def verify(log):
    text = Path(log).read_text(encoding="utf-8")
    if "MORPHCORE_SCHEDULED_RTL_PASSED" not in text:
        raise SystemExit("Missing scheduler pass marker")
    entries = re.findall(r"(?m)^MORPHCORE_SCHEDULED_RESULT ([01]) (\d+) ([0-9a-fA-F]{8})$", text)
    if [(int(tile), int(lane)) for tile, lane, _ in entries] != [
        (tile, lane) for tile in range(2) for lane in range(16)
    ]:
        raise SystemExit("Expected two ordered tiles of sixteen values")
    a = ((1, -3), (-2, 2), (3, -1), (-4, 4))
    b = ((5, 6, -7, 8, -6, 9, 2, -8), (-2, 7, 1, -5, 4, -7, -3, 10))
    result = [[0] * 8 for _ in range(4)]
    for tile, lane, raw in entries:
        row, col = divmod(int(lane), 4)
        col += 4 * int(tile)
        want = sum(int8_product(a[row][k] & 255, b[k][col] & 255) for k in range(2))
        got = int(raw, 16)
        if got >= 1 << 31:
            got -= 1 << 32
        if got != want:
            raise SystemExit(f"C[{row},{col}]: expected {want}, got {got}")
        result[row][col] = got
    for row in result:
        print(" ".join(f"{item:4d}" for item in row))
    print("MORPHCORE_SCHEDULED_PYTHON_PASSED 32/32")


if __name__ == "__main__":
    verify(sys.argv[1])
