"""Compare retire trace and accepted bus transfers against linked firmware symbols."""
from pathlib import Path


def require(ok, message):
    if not ok:
        raise SystemExit("FAIL " + message)
    print("PASS " + message)


symbols = {t[2]: int(t[0], 16) for line in Path('hello.sym').read_text().splitlines()
           if len(t := line.split()) == 3}
trace = [row.split() for row in Path('trace_core_00000000.log').read_text().splitlines()[1:]]
pcs = [int(row[2], 16) for row in trace]
events = [row.split() for row in Path('bus.log').read_text().splitlines()]
fetch = [int(r[2], 16) for r in events if r[1] == 'IF']
writes = [(int(r[2], 16), int(r[3], 16), int(r[4], 16)) for r in events if r[1] == 'WR']
reads = [(int(r[2], 16), int(events[i+1][2], 16))
         for i, r in enumerate(events) if r[1] == 'RD' and events[i+1][1] == 'RSP']
require(fetch[0] == pcs[0] == symbols['_start'] == 0x80, 'reset first fetch and first executed PC = 0x80')
require(any(addr == symbols['greeting'] & ~3 and
            ((word >> (8*(symbols['greeting'] % 4))) & 255) == 0x48 for addr, word in reads),
        f"data port read ASCII H from ROM greeting at 0x{symbols['greeting']:08x}")
require((symbols['data_cookie'], 15, 0xc001c0de) in writes and
        (symbols['data_cookie'], 0xc001c0de) in reads and
        (symbols['bss_cookie'], 15, 0) in writes and (symbols['bss_cookie'], 0) in reads,
        'startup copied initialized data to RAM and cleared BSS; C read both values')
ram = 0x10000000
require([be for a, be, _ in writes if a == ram] == [15, 2, 12] and
        (ram, 0xbeefa544) in reads, 'RAM word/byte/halfword strobes f,2,c and readback beefa544')
sequence = ['branch_taken', 'branch_not_taken', 'ecall_site', 'trap_entry', 'trap_return', 'after_ecall']
positions = [pcs.index(symbols[name]) for name in sequence]
require(positions == sorted(positions) and symbols['branch_skipped'] not in pcs,
        'taken/untaken branches, skipped fail path, ecall handler and return in order')
require(trace[positions[2]][3:5] == ['00000073', '-->ecall'] and
        trace[positions[4]][3:5] == ['30200073', 'mret'] and
        symbols['after_ecall'] == symbols['ecall_site'] + 4,
        'ECALL and MRET executed; return PC equals fault PC + 4')
require((ram+4,15,11) in writes and (ram+8,15,symbols['ecall_site']) in writes,
        f"M-mode mcause=11, mepc=0x{symbols['ecall_site']:08x}")
expected = b'Hello MorphCore\n'
require(bytes(data & 255 for a, _, data in writes if a == 0x20000000) ==
        Path('console.log').read_bytes() == expected,
        f'{len(expected)} MMIO console writes spell Hello MorphCore and newline')
exit_cycle = next(int(r[0]) for r in events if r[1:3] == ['WR', '20000004'])
require([w for w in writes if w[0] == 0x20000004] == [(0x20000004,15,0)] and
        any(r[1] == 'RSP' and int(r[0]) == exit_cycle + 1 for r in events) and 'SIM_EXIT=0 ' in Path('simulator.log').read_text(),
        'single successful SIM_EXIT write, with a response')
