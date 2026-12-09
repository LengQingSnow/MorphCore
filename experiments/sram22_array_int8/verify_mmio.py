#!/usr/bin/env python3
"""Check row-major results observed through the 32-bit MMIO port."""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "models"))
from golden_model import int8_product


def verify(log):
    text = Path(log).read_text(encoding="utf-8")
    if "MORPHCORE_MMIO_RTL_PASSED" not in text:
        raise SystemExit("Missing RTL pass marker")
    results = re.findall(r"(?m)^MORPHCORE_MMIO_RESULT (\d+) (\d+) ([0-9a-fA-F]{8})\r?$", text)
    expected_order = [(job, lane) for job in range(2) for lane in range(16)]
    if [(int(job), int(lane)) for job, lane, _ in results] != expected_order:
        raise SystemExit("Expected 16 ordered 32-bit reads for each of the two jobs")

    for job in range(2):
        words = (0xFC03FE01 if job == 0 else 0xFC03FE80, 0x08F90605,
                 0x04FF02FD, 0xFB0107FE)
        print(f"Job {job}")
        for row in range(4):
            row_results = []
            for col in range(4):
                want = sum(
                    int8_product((words[2 * k] >> (8 * row)) & 0xff,
                                 (words[2 * k + 1] >> (8 * col)) & 0xff)
                    for k in range(2)
                )
                raw = int(results[16 * job + 4 * row + col][2], 16)
                got = raw - (1 << 32) if raw & (1 << 31) else raw
                if got != want:
                    raise SystemExit(f"Job {job} C[{row},{col}]: expected {want}, got {got}")
                row_results.append(got)
            print(" ".join(f"{value:5d}" for value in row_results))
    print("MORPHCORE_MMIO_PYTHON_PASSED 32/32")


if __name__ == "__main__":
    verify(sys.argv[1])
