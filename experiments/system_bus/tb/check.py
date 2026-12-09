"""Independent, transaction-by-transaction scoreboard for the RTL log."""
import sys
from collections import Counter
from pathlib import Path

fw, speed, image = sys.argv[1:]
rom = [int(w, 16) for w in Path(image).read_text().splitlines()]
ram, io = 0x10000000, 0x20000000
memory = {}
counts = Counter()
errors = Counter()
dma_sequence = []
dma_status = []
console = bytearray()
exit_codes = []
first = 0
txn = None
last_cycle = 0
same_ram = 0
all_three = 0
sample = None

def target(h, we, addr):
    if addr % 4:
        return None
    if addr < 4096 and not we:
        return 1
    if ram <= addr < ram+4096 and not (h == 0 and we):
        return 2
    if io <= addr < io+4096 and h != 0:
        return 4
    return None

def words(addr):
    return sum(memory.get(addr+i, 0) << (8*i) for i in range(4))

for line in Path('bus.log').read_text().splitlines():
    c, kind, *fields = line.split()
    last_cycle = c = int(c)
    if kind == 'RAM_CONTENTION':
        same_ram += 1
    elif kind == 'DMA':
        dma_status.append(tuple(map(int, fields)))
    elif kind == 'H':
        assert txn is None, ('overlapping acceptance', line)
        h, req, we, addr, be, wd = (int(v,16) for v in fields)
        winner = next((first+i)%3 for i in range(3) if req & (1<<((first+i)%3)))
        assert h == winner, ('round-robin', line)
        all_three += req == 7
        first = (h+1)%3
        dest = target(h, we, addr)
        gcycle = None
        stalled = 0
        value = 0
        error = dest is None
        txn = (h, we, addr, be, wd)
        hcycle = c
        counts[h] += 1
    elif kind == 'D':
        sel, grant, dw, da, db, dd = (int(v,16) for v in fields)
        assert txn and gcycle is None and sel == dest and grant in (0,sel), line
        assert (dw,da,db,dd) == txn[1:], ('unstable/wrong device request', line)
        if not grant:
            stalled += 1
            continue
        gcycle = c
        assert stalled == (2 if speed == 'slow' else 0), line
        if dest == 1:
            value = rom[addr//4]
        elif dest == 2:
            if we:
                for i in range(4):
                    if be & (1<<i):
                        memory[addr+i] = (wd>>(8*i)) & 255
            else:
                assert all(addr+i in memory for i in range(4) if be & (1<<i)), ('uninitialized read', line)
                value = words(addr)
        elif we and addr == io and be & 1:
            console.append(wd & 255)
        elif we and addr == io+4 and be == 15:
            exit_codes.append(wd)
        else:
            error = True
    elif kind == 'R':
        owner, err, data = (int(v,16) for v in fields)
        assert txn and owner == h and err == error and data == value, (line,txn,value,error)
        if dest is None:
            assert gcycle is None and c == hcycle + 1, ('decode error forwarded or late', line)
        else:
            assert gcycle is not None and c-gcycle == (4 if speed == 'slow' else 1), line
        if fw == 'hello' and addr == io and sample is None:
            sample = (hcycle,gcycle,c,wd & 255)
        if err:
            errors[h,addr] += 1
        if h == 2:
            dma_sequence.append((we,addr,err))
        txn = None
    else:
        raise ValueError(line)

assert txn is None and exit_codes == [0], (txn,exit_codes)
assert Path('console.log').read_bytes() == console
trace = Path('trace_core_00000000.log').read_text()
print(f'PASS {fw}-{speed}: host accepts = responses = {sum(counts.values())}, IF={counts[0]}, data={counts[1]}, DMA={counts[2]}')
print(f'PASS device-side hold {2 if speed=="slow" else 0} cycles before grant; grant-to-response {4 if speed=="slow" else 1} cycles')
if fw == 'hello':
    assert console == b'Hello MorphCore\n'
    assert '-->ecall' in trace and 'mret' in trace
    assert all_three > 0 and same_ram > 0, (all_three,same_ram)
    assert dma_status == [(0,0),(1,0),(2,1),(3,1),(4,0)], dma_status
    expected = []
    for src,dst,n in [(0x80,ram+0x400,64),(ram+0x400,ram+0x600,64)]:
        for i in range(n):
            expected.extend([(0,src+4*i,0),(1,dst+4*i,0)])
    expected += [(0,0x70000000,1),(0,ram+0x400,0),(1,io+8,1),(0,ram+0x400,0),(1,ram+0x800,0)]
    assert expected == dma_sequence
    assert errors == {(2,0x70000000):1,(2,io+8):1}, errors
    dump = [(int(a,16), int(v,16)) for a,v in (r.split() for r in Path('dma-ram.hex').read_text().splitlines())]
    expected_dump = [(ram+b+4*i,rom[0x80//4+i]) for b,n in [(0x400,64),(0x600,64),(0x800,1)] for i in range(n)]
    assert dump == expected_dump
    print(f'PASS CPU/DMA simultaneously requested RAM for {same_ram} cycles; all three requested at {all_three} grant edges')
    print('PASS real DMA: ROM->RAM 64 words, RAM->RAM 64 words, bad read/write and recovery; 129 RAM words checked')
    print(f'PASS Hello MorphCore + LF, exactly 16 writes. First H: CPU grant {sample[0]}, console write {sample[1]}, response {sample[2]}')
else:
    assert not console and not dma_status and counts[2] == 0
    assert errors[1,0x70000000] == errors[1,io+8] == 1 and errors[0,0x70000000] >= 1
    assert trace.count('mret') == 3
    print('PASS CPU traps: load access fault (5), store access fault (7), instruction access fault (1); firmware checked mcause/mepc, returned three times')
print(f'PASS SIM_EXIT=0; final monitored response cycle {last_cycle}')
