"""Compute dense GEMM and spatial convolution independently of RTL packing."""
import sys
from pathlib import Path


def outputs(case):
    if case != 1:
        rows = []
        for m in range(1 if case == 2 else 2):
            row = [sum((4*(m+1)-3*k) * (((n+1)*(k+1))%11-5) for k in range(3))
                   + (3*n-4 if case == 0 else 0) for n in range(5)]
            rows.append(row)
        return rows, 8
    rows = []
    for oy in range(2):
        for ox in range(2):
            row = []
            for co in range(3):
                total = 5*co-3
                for ky in range(3):
                    for kx in range(3):
                        y, x = oy*2+ky-1, ox*2+kx-1
                        if 0 <= y < 3 and 0 <= x < 4:
                            for ci in range(2):
                                total += (5*y+3*x-4*ci-6)*((7*ky+3*kx+2*ci+co)%9-4)
                row.append((max(0, total)*3+2)//4)
            rows.append(row)
    return rows, 16


def pack(rows, bits):
    per_word = 32//bits
    modulo = 1 << bits
    limit = modulo//2
    for row in rows:
        for base in range(0, len(row), per_word):
            yield sum((max(-limit, min(limit-1, value)) % modulo) << (bits*lane)
                      for lane, value in enumerate(row[base:base+per_word]))


def verify(path):
    cases, words = [], []
    lines = path.read_text(encoding="utf-8").splitlines()
    assert "MMIO_BUSY_START_REJECTED" in lines
    assert "MORPHCORE_COMMAND_RTL_PASSED" in lines
    for line in lines:
        fields = line.split()
        if fields[:1] == ["CMD_CASE"]:
            cases.append((int(fields[1]), int(fields[2], 16), int(fields[3], 16)))
        elif fields[:1] == ["CMD_WORD"]:
            words.append((int(fields[1]), int(fields[2]), int(fields[3], 16)))
    expected_cases, expected_words, count = [], [], 0
    for case in (0, 1, 2, 0):
        rows, bits = outputs(case)
        shape = (2 << 16 | 2) if case == 1 else (5 << 16 | len(rows))
        class_result = (1 << 31 | rows[0].index(max(rows[0]))) if case == 2 else 0
        expected_cases.append((case, shape, class_result))
        expected_words.extend((case, i, data) for i, data in enumerate(pack(rows, bits)))
        count += sum(map(len, rows))
    assert cases == expected_cases, (cases, expected_cases)
    assert len(words) == len(expected_words), (len(words), len(expected_words))
    for got, expected in zip(words, expected_words):
        assert got == expected, ("case, SRAM word_index, data", got, expected)
    print(f"MORPHCORE_COMMAND_PYTHON_PASSED {len(words)}/{len(expected_words)} SRAM words, {count} output elements")


if __name__ == "__main__":
    verify(Path(sys.argv[1]))
