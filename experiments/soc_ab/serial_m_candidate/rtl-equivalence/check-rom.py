"""Evaluate the real post-ABC boot cone as exhaustive, bit-parallel word-address truth tables."""
from pathlib import Path
from functools import lru_cache
import re,json,sys
p=Path(sys.argv[1]); root=Path(sys.argv[2])
source=(root/'experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v').read_text()
rtl=source.split('module morphcore_boot_rom (',1)[1].split('endmodule',1)[0]
assert re.search(r'always\s+@\(posedge clk_i\)\s+if \(en_i\)\s+case \(word_i\)',rtl)
assert re.search(r'default:\s*data_o <= 0;\s*endcase',rtl)
assert re.search(r'morphcore_boot_rom boot\(\s*\.clk_i\(clk_i\),\s*\.en_i\(dreq\[0\]\),\s*\.word_i\(addr\[13:2\]\)',source)
pairs=re.findall(r"12'd(\d+): data_o <= 32'h([0-9a-fA-F]{8});",rtl)
words={int(i):int(value,16) for i,value in pairs}
assert len(words)==len(pairs)
m=json.loads((p/'prefix/target.json').read_text())['modules']['morphcore_soc']
drivers={b:c for c in m['cells'].values() for k,d in c['port_directions'].items() if d=='output' for b in c['connections'][k]}
net=lambda n:m['netnames'][n]['bits']; addr=net('addr')[2:14]; enable=net('dreq')[0]; clk=net('clk_i')[0]
assert len(set(addr))==12 and all(type(b) is int for b in addr)
rows=4096; mask=(1<<rows)-1
vals={b:(mask//((1<<(2<<i))-1))*(((1<<(1<<i))-1)<<(1<<i)) for i,b in enumerate(addr)}
seen=set()
@lru_cache(None)
def val(b):
    if b in vals:return vals[b]
    if b in ('0','1'):return mask if b=='1' else 0
    c=drivers[b];t=c['type'];seen.add(b)
    ports=c['connections']; v=lambda pin:val(ports[pin][0])
    if t=='$_NOT_':return mask^v('A')
    a,bb=v('A'),v('B')
    if t=='$_MUX_': s=v('S');return (a&(mask^s))|(bb&s)
    opts={'$_AND_':a&bb,'$_OR_':a|bb,'$_NAND_':mask^(a&bb),'$_NOR_':mask^(a|bb),'$_XOR_':a^bb,'$_XNOR_':mask^(a^bb),'$_ANDNOT_':a&(mask^bb),'$_ORNOT_':a|(mask^bb)}
    if t not in opts: raise ValueError(t)
    return opts[t]
for i,q in enumerate(net('boot.data_o')):
    reg=drivers[q]; pins=reg['connections']
    assert reg['type']=='$_SDFFCE_PP0P_' and pins['C']==[clk] and pins['E']==[enable]
    actual=val(pins['D'][0]) & (mask^val(pins['R'][0]))
    expected=sum(((word>>i)&1)<<addr for addr,word in words.items())
    assert actual==expected,(i,(actual^expected).bit_count())
print(f'PASS frozen RTL -> real generic post-ABC boot ROM, {len(words)} explicit words, zero default on {rows-len(words)} further word addresses.')
print(f'All {rows} 12-bit word addresses x 32 data bits = {rows*32} cases; {len(seen)} unique combinational gate outputs evaluated from their actual pins.')
print('All 32 outputs use clk_i rising edge; dreq[0]=0 holds every possible previous word by the physical enable/priority wiring. dreq[0]=1 returns the specified word including zero default for high addresses.')
