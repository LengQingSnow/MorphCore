#!/usr/bin/env python3
"""Compare complete streamed INT8 GEMM jobs with direct Python multiplication."""
import re
import sys
from pathlib import Path

SHAPES = ((4, 4, 4), (5, 6, 5), (1, 32, 784), (2, 3, 1))


def a_value(job, row, k):
    if job == 2:
        return -128
    if job == 0 and row == 0:
        return 127 if k < 2 else -127
    return (row * 13 + k * 7 + job * 3) % 31 - 15


def b_value(job, k, col):
    if job == 2 and col == 0:
        return -128
    if job == 0 and col == 0:
        return 7
    return (col * 11 + k * 5 + job * 7) % 29 - 14


def verify(log):
    text = Path(log).read_text(encoding="utf-8")
    if "MORPHCORE_GEMM_RTL_PASSED" not in text:
        raise SystemExit("Missing GEMM RTL pass marker")
    entries = re.findall(r"(?m)^MORPHCORE_GEMM_RESULT (\d+) (\d+) (\d+) ([0-9a-fA-F]{12})\s*$", text)
    expected_order = []
    for job, (m, n, _) in enumerate(SHAPES):
        for tile_row in range(0, m, 4):
            for tile_col in range(0, n, 4):
                expected_order.extend(
                    (job, row, col)
                    for row in range(tile_row, min(tile_row + 4, m))
                    for col in range(tile_col, min(tile_col + 4, n))
                )
    if [(int(job), int(row), int(col)) for job, row, col, _ in entries] != expected_order:
        raise SystemExit("Output coordinates are missing, duplicated, or out of tile order")
    for job_s, row_s, col_s, raw in entries:
        job, row, col = int(job_s), int(row_s), int(col_s)
        want = sum(a_value(job, row, k) * b_value(job, k, col) for k in range(SHAPES[job][2]))
        got = int(raw, 16)
        if got >= 1 << 47:
            got -= 1 << 48
        if got != want:
            raise SystemExit(f"job {job}, C[{row},{col}]: expected {want}, got {got}")
    assert int(entries[0][3], 16) == 0, "The signed cancellation case did not produce zero"
    print(f"MORPHCORE_GEMM_PYTHON_PASSED {len(entries)}/{len(expected_order)}")


if __name__ == "__main__":
    verify(sys.argv[1])
