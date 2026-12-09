"""Emit RV32M operand pairs, architectural expected values, and Ibex decode controls."""
from pathlib import Path
import random
import sys

mask = (1 << 32) - 1
def signed(x):
    return x - (1 << 32) if x >= (1 << 31) else x

def calculate(op, a, b):
    sa, sb = signed(a), signed(b)
    if op == 0: return a * b & mask
    if op < 4:
        left = a if op == 3 else sa
        right = sb if op == 1 else b
        return (left * right >> 32) & mask
    if b == 0: return mask if op < 6 else a
    left, right = (sa, sb) if op in (4, 6) else (a, b)
    q = abs(left) // abs(right)
    if (left < 0) != (right < 0): q = -q
    return (q if op < 6 else left-q*right) & mask

# Order follows RISC-V funct3: MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU.
encoding = [(0,0),(1,3),(1,1),(1,0),(2,3),(2,0),(3,3),(3,0)]
boundaries = [0,1,2,0x7fffffff,0x80000000,0x80000001,0xfffffffe,0xffffffff]
rng = random.Random(3812)
pairs = [(a,b) for a in boundaries for b in boundaries]
pairs += [(rng.getrandbits(32),rng.getrandbits(32)) for _ in range(64)]
with Path(sys.argv[1]).open('w') as f:
    for op,(kind,mode) in enumerate(encoding):
        for a,b in pairs:
            print(op,kind,mode,f'{a:08x}',f'{b:08x}',f'{calculate(op,a,b):08x}',file=f)
