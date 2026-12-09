"""Compare bytes decoded from the actual RTL UART with precomputed Python golden values."""
import argparse
import hashlib
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
FRAMES = HERE.parents[1] / 'models/mnist/frames'
CASES = [f'{mode}_{i}' for mode in ('int4', 'int8', 'int16', 'mixed') for i in range(3)]
COUNTERS = ('total_cycles', 'command_busy_cycles', 'command_memory_wait_cycles',
            'gemm_retired_macs', 'dma_payload_bytes', 'system_bus_wait_cycles')

def read_values(lines, label, count):
    rows = [s.split()[1:] for s in lines if s.startswith(label+' ')]
    if len(rows) != 1 or len(rows[0]) != count or any(not re.fullmatch('[0-9a-fA-F]{8}', x) for x in rows[0]):
        raise ValueError(f'expected one {label} row with {count} 32-bit hex words, got {rows}')
    return [int(x, 16) for x in rows[0]]

def signed(word):
    return word if word < 2**31 else word - 2**32

def compare(case, directory):
    golden = json.loads((FRAMES / f'{case}.json').read_text())
    wire = (FRAMES / f'{case}.bin').read_bytes()
    if len(wire) != golden['bytes'] or hashlib.sha256(wire).hexdigest() != golden['sha256']:
        raise ValueError(f'{case}: frame fingerprint differs from golden manifest')
    uart = (directory / 'uart.log').read_bytes()
    lines = uart.decode('ascii').splitlines()
    if lines.count('BOOT OK') != 1 or lines.count('INFER OK') != 1 or any(s.startswith('FAIL') for s in lines):
        raise ValueError(f'{case}: boot or inference completion missing/ambiguous')
    prediction, = read_values(lines, 'CLASS', 1)
    for tag in ('hidden', 'scores'):
        actual = list(map(signed, read_values(lines, tag.upper(), len(golden[tag]))))
        if actual != golden[tag]:
            i = next(k for k, pair in enumerate(zip(actual, golden[tag])) if pair[0] != pair[1])
            raise ValueError(f'{case}: {tag}[{i}] got {actual[i]}, expected {golden[tag][i]}')
    if prediction != golden['prediction']:
        raise ValueError(f'{case}: class {prediction} differs from golden {golden["prediction"]}')
    counters = dict(zip(COUNTERS, read_values(lines, 'METRICS', 6)))
    mode = case.rsplit('_', 1)[0]
    macs = {'int8': 784*32 + 32*10, 'mixed': 784*32, 'int4': 0, 'int16': 0}[mode]
    if counters['total_cycles'] == 0 or counters['gemm_retired_macs'] != macs:
        raise ValueError(f'{case}: unexpected hardware counters {counters}')
    summary = (directory/'sim.log').read_text().splitlines()[-1]
    m = re.fullmatch(r'cycles=(\d+) serial_input_bytes=(\d+) incl_padding=(\d+) PASS=1', summary)
    if not m or int(m[2]) != int(m[3]) or int(m[2]) != (len(wire)+31)//32*32:
        raise ValueError(f'{case}: incomplete UART delivery: {summary}')
    return dict(case=case, label=golden['label'], prediction=prediction, checked_values=42,
                frame_sha256=golden['sha256'], uart_sha256=hashlib.sha256(uart).hexdigest(),
                packet_bytes=len(wire), padded_bytes=int(m[2]), cycles_reset_to_last_uart=int(m[1]), **counters)

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('cases', nargs='*')
    ap.add_argument('--results', type=Path, default=HERE/'results')
    ap.add_argument('--json', type=Path)
    args = ap.parse_args()
    rows = []
    for case in args.cases or CASES:
        if case not in CASES: ap.error(f'unknown case {case}')
        row = compare(case, args.results/case)
        print(f'{case:9} PASS: 32 hidden, 10 scores, class {row["prediction"]}; {row["total_cycles"]} measured cycles')
        rows.append(row)
    print(f'PASS {len(rows)} independent RTL/golden comparisons, {42*len(rows)} integer values, {len(rows)} classes')
    if args.json:
        args.json.write_text(json.dumps(rows, indent=2)+'\n')

if __name__ == '__main__':
    main()
