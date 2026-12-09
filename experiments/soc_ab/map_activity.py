"""Attach measured RTL activity to mapped driver pins with unambiguous Yosys bit aliases."""
from pathlib import Path
import json
import re
import sys
from collections import Counter, defaultdict

def parse_saif(path):
    # This reads Verilator's one-net-per-line SAIF and tracks INSTANCE scopes by indentation.
    nets={}
    hierarchy={}
    details={}
    pin_re = re.compile(r"\((\S+) \(T0 (\d+)\) \(T1 (\d+)\) \(TZ (\d+)\) \(TX (\d+)\) \(TB (\d+)\) \(TC (\d+)\)\)")
    for line in path.open():
        name=line.lstrip()
        level=len(line)-len(name)
        if name.startswith('(INSTANCE '):
            hierarchy[level]=name.split()[1].strip()
            hierarchy={key:value for key,value in hierarchy.items() if key<=level}
        elif name.startswith('(DURATION '):
            details['duration']=int(name.split()[1].rstrip(')'))
        elif name.startswith('(TIMESCALE '):
            details['timescale']=name.split()[1].rstrip(')')
        elif hierarchy.get(3)=='chip':
            match=pin_re.fullmatch(name.rstrip())
            if match:
                prefix='.'.join(hierarchy[key] for key in sorted(hierarchy) if key>3)
                signal=match.group(1).replace('\\','')
                key=prefix+'.'+signal if prefix else signal
                t0,t1,tz,tx,tb,tc=map(int,match.groups()[1:])
                if tz or tx or tb or t0+t1!=details['duration']:
                    raise ValueError(f'unexpected incomplete activity {key}')
                if key in nets: raise ValueError('duplicate signal '+key)
                nets[key]=(t1,tc)
    assert details['timescale']=='1ns' and nets['clk_i'][1] >= details['duration']/5-1
    return nets,details['duration']

def bit_labels(name,port):
    bits=port['bits']
    base=port.get('offset',0)
    for pos,bit in enumerate(bits):
        index=len(bits)-1-pos if port.get('upto') else pos
        suffix=f'[{base+index}]' if len(bits)>1 or base else ''
        yield name+suffix,bit

def main(mapped,activity,destination):
    soc=json.loads(mapped.read_text())['modules']['morphcore_soc']
    rtl,duration=parse_saif(activity)
    annotated={}
    conflicts=set()
    for name,net in soc['netnames'].items():
        for label,bit in bit_labels(name,net):
            if not isinstance(bit,int) or label not in rtl: continue
            val=rtl[label]
            if bit in annotated and annotated[bit]!=val: conflicts.add(bit)
            else: annotated[bit]=val
    for bit in conflicts: annotated.pop(bit)
    stats=Counter()
    def esc(name):
        return name.replace('[',r'\[').replace(']',r'\]')
    def group(sig,t1,tc):
        return f'({esc(sig)} (T0 {duration-t1}) (T1 {t1}) (TZ 0) (TX 0) (TB 0) (TC {tc}))'
    with destination.open('w') as out:
        print(f'(SAIFILE (SAIFVERSION "2.0") (DIRECTION "backward") (DIVIDER /) (TIMESCALE 1ns) (DURATION {duration})\n(INSTANCE mapped',file=out)
        print('(NET',file=out)
        for name,port in soc['ports'].items():
            for label,bit in bit_labels(name,port):
                if bit in annotated:
                    print(group(label,*annotated[bit]),file=out)
                    stats['top_pins']+=1
        print(')',file=out)
        for cell,description in soc['cells'].items():
            typ=description['type']
            if typ.startswith('$'): continue
            pins=[]
            for pin,direction in description['port_directions'].items():
                if direction not in ('output','input','inout'): continue
                bits=description['connections'][pin]
                for i,bit in enumerate(bits):
                    if not isinstance(bit,int): continue
                    stats['connected_functional_cell_pins']+=1
                    category=('macro' if typ.startswith('sram22_') else
                              'register' if re.search(r'__([es]?df|df|dl|sd)',typ) else 'logic')
                    stats[category+'_pins']+=1
                    if bit in annotated:
                        label=pin if len(bits)==1 else f'{pin}[{i}]'
                        pins.append(group(label,*annotated[bit]))
                        stats[category+'_matched_pins']+=1
            if pins:
                print('(INSTANCE '+esc(cell)+' (NET '+' '.join(pins)+'))',file=out)
        print('))',file=out)
    mac_valid={name:float(t1)/10 for name,(t1,_) in rtl.items() if name.endswith('.u_mac.pe_out_valid')}
    assert len(mac_valid)==16, list(mac_valid)
    print(json.dumps({'rtl_signals':len(rtl),'matched_bits':len(annotated),'ambiguous_bits_skipped':len(conflicts),
                      'duration_ns':duration,'array_mac_output_valid_cycles':mac_valid,**stats},indent=2))
if __name__=='__main__':main(*(Path(x) for x in sys.argv[1:]))
