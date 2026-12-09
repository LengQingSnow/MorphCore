#!/usr/bin/env python3
"""Compare the 4x4 RTL with full-K dot products computed by Python."""

import argparse
import random
import subprocess
from pathlib import Path


def pack(values, width):
    mask = (1 << width) - 1
    return sum((value & mask) << (i * width) for i, value in enumerate(values))


def pack_int4_beat(vectors, start, valid_lanes):
    nibbles = [values[start:start + 4] + [7] * (4 - valid_lanes) for values in vectors]
    return pack([pack(lanes, 4) for lanes in nibbles], 16)


def build_case(mode, k, seed, extreme=False):
    bits = (4, 8, 16)[mode]
    rng = random.Random(seed)
    lower = -(1 << (bits - 1))
    upper = (1 << (bits - 1)) - 1
    bias = [-(1 << 31), (1 << 31) - 1] + [i * (-1 if i % 2 else 1) for i in range(2, 16)]
    a = [[lower if extreme else rng.randint(lower, upper) for _ in range(k)] for _ in range(4)]
    b = [[lower if extreme else rng.randint(lower, upper) for _ in range(k)] for _ in range(4)]
    expected = [
        sum(x * y for x, y in zip(a[row], b[col])) + bias[4 * row + col]
        for row in range(4)
        for col in range(4)
    ]
    beats = []
    if mode == 0:
        for begin in range(0, k, 4):
            # Pad with a nonzero operand so a broken tail mask changes the result.
            lanes = min(4, k - begin)
            beats.append((pack_int4_beat(a, begin, lanes), pack_int4_beat(b, begin, lanes)))
    else:
        high = 0xA500 if mode == 1 else 0
        mask = (1 << bits) - 1
        for i in range(k):
            beats.append((pack([high | (v[i] & mask) for v in a], 16),
                          pack([high | (v[i] & mask) for v in b], 16)))
    return mode, k, bias, beats, expected


def decode(value, width):
    mask = (1 << width) - 1
    fields = [(value >> (i * width)) & mask for i in range(16)]
    return [field - (1 << width) if field & (1 << (width - 1)) else field for field in fields]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rtl", type=Path, required=True, help="Path to the accumulator implementation")
    parser.add_argument("--output", type=Path, required=True, help="Run directory for stimulus and logs")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    cases = [
        build_case(2, 17, 353, extreme=True),
        build_case(2, 784, 354, extreme=True),
        build_case(2, 784, 355),
        build_case(1, 17, 356),
        build_case(0, 65, 357),
    ]
    with (output / "stimulus.txt").open("w") as stream:
        print(len(cases), file=stream)
        for mode, k, bias, beats, _ in cases:
            print(mode, k, len(beats), f"{pack(bias, 32):0128x}", file=stream)
            for a, b in beats:
                print(f"{a:016x} {b:016x}", file=stream)

    sources = [
        "experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv",
        "rtl/processing_element/morphcore_mac.sv",
        "rtl/pe_array/morphcore_array.sv",
        "rtl/pe_array/morphcore_array_4x4.sv",
        "verification/testbench/tb_k_accumulator_python_vectors.sv",
    ]
    subprocess.run(
        ["iverilog", "-g2012", "-s", "tb_k_accumulator_python_vectors", "-o", str(output / "sim.vvp"),
         *(str(root / name) for name in sources), str(args.rtl.resolve())],
        check=True, timeout=30,
    )
    run = subprocess.run(["vvp", "./sim.vvp"], cwd=output, text=True, capture_output=True, timeout=60)
    (output / "python_check_simulation.log").write_text(run.stdout + run.stderr)
    if run.returncode:
        raise RuntimeError(run.stdout + run.stderr)
    results = [line.split() for line in run.stdout.splitlines() if line.startswith("RESULT ")]
    if len(results) != len(cases):
        raise AssertionError(f"Expected {len(cases)} tiles, got {len(results)}")
    for case_id, (record, case) in enumerate(zip(results, cases)):
        _, idx, cycles, tile = record
        mode, k, _, _, expected = case
        if int(idx) != case_id:
            raise AssertionError(f"Unexpected result position {idx}, expected {case_id}")
        for lane, (actual, want) in enumerate(zip(decode(int(tile, 16), 48), expected)):
            if actual != want:
                raise AssertionError(f"INT{(4, 8, 16)[mode]} K={k} lane={lane}: {actual} != {want}")
        print(f"INT{(4, 8, 16)[mode]} K={k}: 16/16 matched, {cycles} cycles to out_valid")
    print(f"PYTHON_GOLDEN_PASS {len(cases) * 16} outputs")


if __name__ == "__main__":
    main()
