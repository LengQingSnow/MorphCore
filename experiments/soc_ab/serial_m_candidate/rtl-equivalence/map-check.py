"""Build bin/one-hot logic from 64 real FSM tables for a one-step, all-input comparison."""
from pathlib import Path
import json
import subprocess
import check_helpers as h

w=Path('/work/fsm-map')
w.mkdir(exist_ok=True)
before=h.read_tables(Path('/work/fsm-before.dump'))
after=h.read_tables(Path('/work/fsm-after.dump'))
modules=[]
for i,name in enumerate(sorted(before)):
    for variant,table in [('bin',before),('hot',after)]:
        info,pins=table[name]
        mod=f'{variant}{i}'
        text=['module \\'+mod,'  wire input 1 \\clk','  wire input 2 \\rst',
              f'  wire width {info["CTRL_IN_WIDTH"]} input 3 \\inp',
              f'  wire width {info["CTRL_OUT_WIDTH"]} output 4 \\out',
              '  cell $fsm $fsm$\\state_q$1']
        for k,v in info.items(): text.append(f'    parameter \\{k} {v}')
        rst = pins['ARST'] if "'" in pins['ARST'] else '\\rst'
        if info['STATE_RST'] == "32'"+'1'*32 and rst=='\\rst':
            raise ValueError('Unspecified reset value cannot be used with a variable reset input')
        text.extend(['    parameter \\NAME "\\\\state_q"','    connect \\CLK \\clk',
             '    connect \\ARST '+rst,'    connect \\CTRL_IN \\inp','    connect \\CTRL_OUT \\out','  end','end'])
        modules.append('\n'.join(text))
(w/'fsms.il').write_text('\n'.join(modules)+'\n')
(w/'map.ys').write_text('read_rtlil fsms.il\nfsm_map\nwrite_json mapped.json\n')
subprocess.run(['yosys','-Q','-T','-ql','map.log','map.ys'],cwd=w,check=True)
