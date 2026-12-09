"""Golden integer arithmetic and packed SRAM checks for Stage 3.7.2."""
import argparse
import random
from pathlib import Path


def transform(acc, bias, relu, multiplier, shift, bits):
    value = acc + bias
    if relu:
        value = max(0, value)
    magnitude = abs(value * multiplier)
    if shift:
        magnitude = (magnitude + (1 << (shift - 1))) // (1 << shift)
    rounded = -magnitude if value < 0 else magnitude
    limit = 1 << (bits - 1)
    return value, max(-limit, min(rounded, limit - 1))


def generate_vectors(path):
    directed = [
        (101, 5, 1, 3, 3), (-30, 5, 1, 3, 3), (400, 5, 1, 3, 3),
        (1, 0, 0, 1, 1), (-1, 0, 0, 1, 1), (-3, 0, 0, 1, 1),
        (15, 0, 0, 1, 1), (-17, 0, 0, 1, 1), (-16, 0, 0, 1, 1),
        (127, 0, 0, 1, 0), (128, 0, 0, 1, 0), (-129, 0, 0, 1, 0),
        ((1 << 47) - 1, (1 << 31) - 1, 0, 65535, 47),
        (-(1 << 47), -(1 << 31), 0, 65535, 47),
        (-(1 << 47), -(1 << 31), 0, 65535, 63),
        ((1 << 47) - 1, 0, 0, 0, 0), (32768, 0, 0, 1, 0),
    ]
    rng = random.Random(372)
    with path.open("w", encoding="ascii") as stream:
        for mode, bits in enumerate((4, 8, 16)):
            samples = directed + [
                (rng.randrange(-(1 << (size-1)), 1 << (size-1)),
                 rng.randrange(-(1 << (bias-1)), 1 << (bias-1)), rng.randrange(2),
                 rng.randrange(65536), rng.randrange(64))
                for size, bias in [(11, 8), (26, 20), (48, 32)] * 32
            ]
            for a, b, relu, mul, shift in samples:
                score, output = transform(a, b, relu, mul, shift, bits)
                fields = (a & ((1 << 48)-1), b & 0xffffffff, relu, mul, shift, mode,
                          score & ((1 << 49)-1), output & 0xffff)
                print(*(f"{field:x}" for field in fields), file=stream)


def operand(scenario, is_b, index, term):
    if scenario == 0:
        return 10 + 2 * index if is_b else 50
    if scenario == 4:
        return (-2 if index in (1, 3) else -9 - index) if is_b else 1
    if scenario == 3:
        return -11 if is_b else index % 49 - 24
    if is_b:
        return (index * 7 + term * 3 + 4) % 23 - 11
    return (index * 3 + term * 5 + 1) % 19 - 9


def bias_at(scenario, col):
    if scenario == 0:
        return 0
    if scenario == 2 and col < 2:
        return (2**31 - 1, -(2**31))[col]
    return 17 * col - 23


def expected():
    settings = [(1, 9, 1, 8, 3, 3, True, True, True),
                (5, 9, 5, 4, 13, 5, True, False, False),
                (2, 5, 3, 16, 65535, 5, True, False, False),
                (248, 1, 1, 8, 1, 2, False, False, False),
                (1, 5, 1, 8, 1, 0, False, False, True)]
    for scenario, (m, n, k, bits, mul, shift, bias, relu, classify) in enumerate(settings):
        scores, words = [], []
        per_word = 32 // bits
        for row in range(m):
            packed = [0] * ((n + per_word - 1) // per_word)
            for col in range(n):
                acc = sum(operand(scenario, False, row, t) * operand(scenario, True, col, t)
                          for t in range(k))
                score, output = transform(acc, bias_at(scenario, col) if bias else 0,
                                          relu, mul, shift, bits)
                packed[col // per_word] |= (output & ((1 << bits)-1)) << (col % per_word * bits)
                scores.append(score)
            words.extend(packed)
        index = scores.index(max(scores)) if classify else 0
        yield scenario, int(classify), index, words


def verify(path):
    jobs, words = [], []
    lines = path.read_text(encoding="utf-8").splitlines()
    for line in lines:
        fields = line.split()
        if fields and fields[0] == "POST_JOB":
            jobs.append(tuple(map(int, fields[1:])))
        elif fields and fields[0] == "POST_WORD":
            words.append((int(fields[1]), int(fields[2]), int(fields[3], 16)))
    repeated = list(expected())
    repeated.append(repeated[0])
    expected_jobs = [(case, flag, index) for case, flag, index, _ in repeated]
    expected_words = [(case, offset, value) for case, _, _, values in repeated
                      for offset, value in enumerate(values)]
    assert jobs == expected_jobs, (jobs, expected_jobs)
    assert len(words) == len(expected_words), (len(words), len(expected_words))
    for got, want in zip(words, expected_words):
        assert got == want, ("(case, word offset, value)", got, want)
    assert "MORPHCORE_POST_RTL_PASSED" in lines
    print(f"MORPHCORE_POST_PYTHON_PASSED {len(words)}/{len(expected_words)} SRAM words")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("mode", choices=["vectors", "verify"])
    parser.add_argument("path", type=Path)
    args = parser.parse_args()
    (generate_vectors if args.mode == "vectors" else verify)(args.path)
