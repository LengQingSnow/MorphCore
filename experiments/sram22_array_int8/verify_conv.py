"""Check CNN results against direct spatial loops, without using GEMM packing."""
import sys
from pathlib import Path

# op, height, width, Cin, Cout, output bits, multiplier, shift, stride, pad, bias, relu
CASES = [
    (0, 2, 3, 3, 5, 8, 3, 2, 1, 0, True, True),
    (1, 4, 5, 2, 5, 4, 5, 4, 1, 0, True, False),
    (1, 5, 4, 3, 3, 16, 1, 0, 2, 1, True, False),
    (1, 1, 1, 1, 1, 8, 1, 0, 1, 1, False, False),
    (2, 5, 5, 5, 5, 8, 1, 0, 2, 0, False, False),
    (3, 5, 5, 3, 3, 8, 1, 0, 2, 0, False, False),
]


def feature(case, y, x, c):
    if case == 4:
        return -128 + (11 * y + 3 * x + c) % 31
    if case == 5:
        return (-(3 + (y + x) % 2), 2 + (y + x) % 2, (y + x) % 2 - 1)[c]
    return (11 * y + 5 * x + 3 * c + 7 * case) % 27 - 13


def round_shift(value, bits):
    if bits == 0:
        return value
    magnitude = (abs(value) + 2 ** (bits - 1)) // 2**bits
    return -magnitude if value < 0 else magnitude


def compute(case):
    op, h, w, ci, co, bits, mul, shift, stride, pad, bias, relu = CASES[case]
    kernel = [1, 3, 2, 2][op]
    oh, ow = ((size + 2 * pad - kernel) // stride + 1 for size in (h, w))
    per_word, limit = 32 // bits, 2 ** (bits - 1)
    words, count = [], 0
    for oy in range(oh):
        for ox in range(ow):
            row = [0] * ((co + per_word - 1) // per_word)
            for oc in range(co):
                if op >= 2:
                    samples = [feature(case, 2 * oy + y, 2 * ox + x, oc)
                               for y in range(2) for x in range(2)]
                    q = max(samples) if op == 2 else round_shift(sum(samples), 2)
                else:
                    acc = 9 * oc - 11 if bias else 0
                    for ky in range(kernel):
                        for kx in range(kernel):
                            y, x = oy * stride + ky - pad, ox * stride + kx - pad
                            if 0 <= y < h and 0 <= x < w:
                                for ic in range(ci):
                                    weight = (7 * ky + 3 * kx + 5 * ic + 11 * oc + case) % 17 - 8
                                    acc += feature(case, y, x, ic) * weight
                    q = round_shift((max(0, acc) if relu else acc) * mul, shift)
                q = min(limit - 1, max(-limit, q))
                row[oc // per_word] |= (q % (2 * limit)) << (oc % per_word * bits)
                count += 1
            words.extend(row)
    return (oh, ow), words, count


def verify(path):
    expected_cases, expected_words, expected_count = [], [], 0
    for case in [*range(len(CASES)), 0]:
        shape, words, count = compute(case)
        expected_cases.append((case, *shape))
        expected_words.extend((case, i, word) for i, word in enumerate(words))
        expected_count += count
    cases, words = [], []
    lines = path.read_text(encoding="utf-8").splitlines()
    for line in lines:
        a = line.split()
        if a and a[0] == "CNN_CASE":
            cases.append(tuple(map(int, a[1:4])))
        if a and a[0] == "CNN_WORD":
            words.append((int(a[1]), int(a[2]), int(a[3], 16)))
    assert "MORPHCORE_CNN_RTL_PASSED" in lines
    assert cases == expected_cases, (cases, expected_cases)
    assert len(words) == len(expected_words), (len(words), len(expected_words))
    for got, want in zip(words, expected_words):
        assert got == want, ("case, offset, word", got, want)
    print(f"MORPHCORE_CNN_PYTHON_PASSED {len(words)}/{len(expected_words)} SRAM words, "
          f"{expected_count} output elements")


if __name__ == "__main__":
    verify(Path(sys.argv[1]))
