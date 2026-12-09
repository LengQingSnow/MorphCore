"""Build comparable full-SoC numbers from UART, RTL activity and synthesis evidence."""
import gzip,hashlib,json,re,sys
from pathlib import Path

here=Path(__file__).resolve().parent
root=here.parent.parent
out=here/'results'
sys.path.insert(0,str(root/'models/mnist'))
from check_frames import golden_from_frame

def one(pat,text):
    found=re.findall(pat,text,re.M)
    if len(found)!=1: raise ValueError((pat,found))
    return found[0]
def signed(word):
    val=int(word,16)
    return val-(1<<32) if val>=1<<31 else val
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    physical=root/'physical/soc_sky130hd'
    frame=root/'models/mnist/frames/int8_0.bin'
    reference=json.loads(frame.with_suffix('.json').read_text())
    h,z=golden_from_frame(frame)
    assert reference['sha256']==digest(frame) and h==reference['hidden'] and z==reference['scores']
    macro=root/'experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib'
    macro_area=float(one(r'^\s*area\s*:\s*([\d.]+)',macro.read_text()))
    with gzip.open(here/'frozen/config.mk.gz','rt') as f: config=f.read()

    x0,y0,x1,y1=map(float,one(r'^export DIE_AREA = (\d+) (\d+) (\d+) (\d+)$',config))
    die=(x1-x0)*(y1-y0)/1e6
    # Preserve the report for this exact A/B pair, even if a future ECO changes the released SoC.
    ev=out/'eval6/synth_stat.txt'
    if not ev.exists():
        official=physical/'artifacts/reports/sky130hd/morphcore_soc/tt_10ns/synth_stat.txt'
        mapped=physical/'artifacts/results/sky130hd/morphcore_soc/tt_10ns/1_synth.v'
        assert digest(mapped)==(out/'eval6/mapped-sha256.txt').read_text().strip()
        ev.write_bytes(official.read_bytes())
    stats={}
    for v in ['original','eval6']:
        d=out/v
        st=(d/'synth_stat.txt').read_text()
        macros=int(one(r'^\s*(\d+)\s+\S+\s+sram22_256x32m4w8$',st))
        assert macros==13
        area=float(one(r'Chip area for module .*?:\s*([\d.]+)',st))
        cells=int(one(r'^\s*(\d+)\s+\S+\s+cells$',st))
        uart=(d/'uart.log').read_text()
        assert [signed(x) for x in one(r'^HIDDEN (.*)$',uart).split()]==h
        assert [signed(x) for x in one(r'^SCORES (.*)$',uart).split()]==z
        assert int(one(r'^CLASS (\w+)$',uart),16)==z.index(max(z))==reference['label']
        metrics=[int(x,16) for x in one(r'^METRICS (.*)$',uart).split()]
        assert metrics[3]==784*32+32*10
        vals=dict(label=reference['label'],hidden_matched=len(h),logits_matched=len(z),macros=macros,
                  stdcell_count=cells-macros,area_with_macros_um2=area,stdcell_area_um2=area-macros*macro_area,
                  sequential_area_um2=float(one(r'of which used for sequential elements:\s*([\d.]+)',st)),
                  firmware_cycles=metrics[0],npu_busy=metrics[1],npu_memory_wait=metrics[2],macs=metrics[3],
                  dma_bytes=metrics[4],bus_wait=metrics[5])
        for window,simfile in [('gemm','sim'),('frame','frame')]:
            sim=(d/(simfile+'.log')).read_text()
            assert 'PASS=1' in sim
            begin,end,cycles=map(int,one(r'^SAIF_\w+ begin=(\d+) end(?:_exclusive)?=(\d+) clocks=(\d+)$',sim))
            assert end-begin==cycles
            m=json.loads((d/(window+'-map.json')).read_text())
            assert m['duration_ns']==10*cycles
            sta=(d/(window+'-sta.log')).read_text()
            totals=re.findall(r'^Total\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+100\.0%',sta,re.M)
            assert len(totals)==2
            power=float(totals[-1][-1])
            anno=int(one(r'^saif\s+(\d+)',sta)); un=int(one(r'^unannotated\s+(\d+)',sta))
            macs=metrics[3] if window=='frame' else 1*4*784
            pulses=sum(m['array_mac_output_valid_cycles'].values())
            gops=(2*macs)/(10*cycles)
            vals[window]=dict(start=begin,end_exclusive=end,cycles=cycles,macro_mac_count=macs,
                              matched=anno,unannotated=un,direct_annotation_pct=100*anno/(anno+un),
                              average_mw=1000*power,energy_mj=power*10*cycles*1e-6,
                              actual_gops_at_nominal_clock=gops,gops_per_w=gops/power,
                              gops_per_planned_die_mm2=gops/die,gops_per_mapped_area_mm2=gops/(area/1e6),
                              physical_lane_results=pulses,useful_lane_share_pct=100*macs/pulses,
                              useful_share_of_ii2_slots_pct=100*macs/(cycles*16/2))
            if window=='frame':
                vals['setup_ws_ns']=float(one(r'^worst slack max ([-\d.]+)$',sta))
                vals['setup_tns_ns']=float(one(r'^tns max ([-\d.]+)$',sta))
                vals['sta_fmax_mhz']=float(one(r'core_clock period_min = [\d.]+ fmax = ([\d.]+)',sta))
        stats[v]=vals
    assert (out/'original/uart.log').read_bytes()==(out/'eval6/uart.log').read_bytes()
    summary=dict(frame_sha256=digest(frame),sram_macro_area_um2=macro_area,planned_die_mm2=die,variants=stats)
    (out/'comparison.json').write_text(json.dumps(summary,indent=2)+'\n')
    print(json.dumps(summary,indent=2))
if __name__=='__main__':main()
