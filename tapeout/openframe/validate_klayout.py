"""Validate the independent KLayout handoff against raw outputs.
This local profile always requires a successful physical hierarchy comparison.
The historical default platform check has its own recorded status.
"""
import csv,hashlib,json,re,gzip
import xml.etree.ElementTree as ET
from pathlib import Path
from collections import Counter
TOP='openframe_project_wrapper'
CORE='morphcore_soc'
RAM='sram22_256x32m4w8'
def need(ok,*why):
    if not ok:raise ValueError(why)
def load(p):return json.loads(p.read_text(encoding='utf8'))
def sig(p,method='sha256'):
    h=hashlib.new(method)
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1<<20),b''):h.update(b)
    return h.hexdigest()
def text(p):return p.read_text(encoding='utf8')
def check_front(base):
    pre=base/'reports/precheck'
    a=load(pre/'audit.json');b=load(pre/'hierarchy/audit.json')
    gds=base/'gds'/(TOP+'.gds')
    g=sig(gds)
    need(g==a['gds_sha256']==b['gds_sha256'],'different GDS files')
    for folder in [pre,pre/'hierarchy']:
        need(text(folder/'logs/gds.info').strip()==gds.name+': '+sig(gds,'sha1'),folder,'GDS input digest')
    order=load(pre/'checks.json')['default']
    need(len(order)==14 and a['expected']==order and order[-3:]==['lvs','oeb','rom_image_check'],'sequence')
    lines=text(pre/'completed-rows.txt').strip().splitlines()
    need(len(lines)==11 and all(re.search(r'^\[\s*'+str(i)+r'/14\].+ PASS\s+\([0-9.]+s\)$',s) for i,s in enumerate(lines,1)),'incomplete pass records')
    need(all(a['status'][k]=='pass' for k in order[:11]),'default prefix checks')
    need(a['full_precheck_passed'] is False and a['status']['lvs']=='incomplete','mislabelled prior run')
    need(a['tool_version']==b['tool_version']=='1.4.0' and b['official_passed_as_requested'] and b['status']['rom_image_check']=='pass','ROM subset')
    need(all(text(pre/'hierarchy'/f).strip()=='0' for f in ['official.exit','docker.exit']) and
         'Every programmable ROM instance has its image' in text(pre/'hierarchy/logs/precheck.log'),'ROM raw evidence')
    totals=sorted((pre/'logs').glob('*.total'))
    need(len(totals)==7 and all(text(t).strip()=='0' for t in totals),'XOR and six KLayout totals')
    for key in order[2:8]+['spike']:
        q=ET.parse(pre/'outputs/reports'/(key+'_check.xml')).getroot()
        need(q.tag=='report-database' and not q.findall('.//item'),key,'geometry marker')
        if key!='spike':need(q.findtext('top-cell')==TOP,key,'unexpected top')
    print('OK  assembled GDS, first 11 cf-precheck results and separate ROM check')
    return g
def check_dv(base):
    root=base/'reports/dv'
    for mode in ('gl','signal','sdf','rtl'):
        r=load(root/mode/'result.json')
        need(r['functional_udp_delay_ps']==(1 if mode in ['gl','signal'] else None),mode,'functional scheduling setting')
        need(r['frequency_mhz']==50 and r['dma_transfers']==2 and r['tx_bytes']==119,mode,'workload')
        sim=text(root/mode/'sim.log')
        need(sim.count('OPENFRAME_BOOT_PASS ')==1 and sim.count('DMA_PASS transfers=2 bank4_words=3 bank8_words=6 bytes=36')==1 and
             sim.count('# DMA_WRITE ')==9 and 'BOOT OK' in sim and '# Errors: 0,' in sim,mode,'console evidence')
        if mode=='sdf':
            need('SDF_PROBE pad0_to_bank4_clk_ps=1868' in sim and r['warnings']['vsim-SDF-3438']==9,'SDF annotation')
    print('OK  boot, UART and DMA records, SDF clock observation')
def check_cvc_messages(raw,spice):
    bad=[row for row in raw.splitlines() if row.startswith(('** ERROR:', 'ERROR:', 'WARNING: unsupported devices'))]
    need(not bad,'CVC reader warnings',bad[:3])
    total=sum(spice['expanded_devices'].values())+len(spice['port_aliases'])
    need(raw.count('CVC: End:')==1 and f'{total}({total}) devices.' in raw,'CVC device census',total)

def check_oeb(base,folder,spice):
    modes=list(csv.DictReader((base/'verilog/dv/gpio_modes.csv').open(encoding='utf8')))
    need(len(modes)==44 and [int(z['gpio']) for z in modes]==list(range(44)),'GPIO schedule')
    report=text(folder/'cvc.oeb.report')
    rc=load(folder/'oeb.json')
    need(rc['passed'] and rc['cf_precheck']=='1.4.0' and rc['spice_sha256']==spice['sha256'] and rc['gds_sha256']==spice['gds'],'OEB inputs')
    need('Running: run_oeb_check --noextract' in text(folder/'oe-stage.log'),'incorrect OEB mode')
    need('ERROR:' not in report,'OEB errors')
    with gzip.open(folder/'OEB_check.log.gz','rt',errors='replace') as stream:
        check_cvc_messages(stream.read(),spice)
    modes_to_name={'0':'ANALOG','1':'INPUT_NOPULL','3':'INPUT_PULLUP','4':'OUTPUT'}
    parsed={}
    for line in report.splitlines():
        if not re.match(r'^\s*\d+\s*\|',line):continue
        gpio,inp,out,analog,levels,code=map(str.strip,line.split('|'))
        idx=int(gpio);row=modes[idx]
        need(idx not in parsed,'repeated GPIO',idx)
        name=modes_to_name[row['mode']]
        need(code.startswith(row['DM']+'000000'+row['INP_DIS']+'0 -> USER_STD_'+name),'mode',idx,code)
        need(levels=='/'.join([('vccd1' if row['OE_N']=='1' else 'vssd1')]*3),'OEB level',idx,levels)
        if row['mode'] in ('1','3'):need(inp.isdigit() and int(inp)>0,'unconnected input',idx,inp)
        if row['mode']=='4':need(out.isdigit() and int(out)>0,'unconnected output',idx,out)
        parsed[idx]=code
    need(len(parsed)==44,'coverage',len(parsed))
    warnings=re.findall(r'^GPIO\s+([0-9]+): Warning: (.+)$',report,re.M)
    idle={int(x['gpio']) for x in modes if x['mode']=='0' and x['macro_port']=='unused'}
    need(len(warnings)==len(idle)==25 and {int(i) for i,q in warnings if q=='missing analog connection to analog gpio'}==idle,'review GPIO warnings',warnings)
    summary=rc['report']['summary']
    need(summary['total']==44 and summary['errors']==0 and summary['warnings']==25,'report summary',summary)
    need(text(folder/'rc.txt').strip()=='0','OEB stage failed')
    print('OK  44 GPIOs, no OEB errors. 25 unconnected analog-mode warnings match the 25 unused GPIOs.')
def verify(base):
    g=check_front(base)
    check_dv(base)
    d=base/'reports/klayout'
    def stage(tag):
        sub=d/tag
        log=text(sub/'run.log')
        need(text(sub/'rc.txt').strip()=='0' and log.count('exit=0 wall_seconds=')==1,'unsuccessful run',tag)
        need('CPU quota 400000 100000' in log and 'KLayout 0.30.12' in log and '\noom_kill 0\n' in log,'process status',tag)
        return log
    for tag in ('physical','intents','layout','devices','probes','compare','chip','oeb'):stage(tag)
    source=d/'physical'
    recorded={q[1]:q[0] for q in [s.split(None,1) for s in text(source/'design.sha256').splitlines()]}
    need(recorded['/job/package/gds/'+TOP+'.gds']==g,'extraction input')
    for suffix in ['physical.lvs','physical.sh']:
        need(recorded['/job/klvs/recipe/'+suffix]==sig(base/'independent_lvs/recipe'/suffix),suffix)
    need(sig(source/'derived.l2n.gz')==text(source/'derived.sha256').split()[0],'layout-to-netlist database')
    verify_graph(base,d,g)
    print('Independent local profile confirmed. The original default platform precheck remains incomplete.')

def verify_graph(base,d,g):
    v=load(d/'partition.json')
    s=load(d/'compare/leaf-compare.json')
    r=load(d/'devices/geometry-summary.json')
    h=load(d/'chip/hierarchical-match.json')
    side=load(d/'probes/landings.json')
    need(v['passed'] and v['gds']==h['gds_sha256']==side['gds']==g and h['matched'] and h['top']==TOP,'LVS result')
    need(len(v['negative_controls'])==4 and h['negative_control_rejected'] and len(s['refused_faults'])==5 and all(s['refused_faults'].values()),'negative controls')
    raw=load(d/'faults/unsegmented-poly.json')
    ctl=text(d/'faults/unsegmented-poly.log')
    need(raw['classification']=='negative control only' and not raw['unsegmented_poly_match']
         and raw['gds']==g and raw['examined_core_instances']==246683 and raw['source_l2n']==text(d/'faults/unsegmented-l2n.sha256').split()[0],'control identity')
    need(g in ctl and sig(d/'faults/unsegmented-poly.lvs') in ctl and 'exit=0 wall_seconds=' in ctl,'control input')
    need(len(raw['affected'])==10 and len({i['expected'] for i in raw['affected']})==10
         and all(i['source'].endswith('/LO') and i['observed']=='VSS' for i in raw['affected']),'constant-cell control')
    need(s['input_spice_sha256']==sig(base/'independent_lvs/reference/sky130_fd_sc_hd.spice'),'HD SPICE')
    for dirname,files in [('layout',['cells.tsv.gz','nodes.tsv.gz','hierarchy.json']),('probes',['bridges.json','bulk.json','core-contacts.json','landings.json'])]:
        for f in files:need(sig(d/dirname/f)==v['physical_input_sha256'][f],f)
    need(len(side['rows'])==1236 and not side['misses'] and len(load(d/'probes/core-contacts.json'))==298,'probe count')
    body=load(d/'probes/bulk.json')
    markers=r['body_projection']['markers']
    need(len(markers)==6 and body[CORE]['projected']==markers,'VNB label geometry')
    for cell,ct in ((CORE,155185),(TOP,2)):
        a=body[cell]
        need(a['total']==ct and a['outside_area_nm2']==0 and a['covered_area_nm2']>0,'substrate and diode coverage',cell)
        need(all(markers[k]==row and row['label']=='VNB' for k,row in a['projected'].items()),'physical bulk label',cell)
    need(v['top_logical_nets']==325 and v['labels']==913 and v['auxiliary_islands']==22,'OpenFrame boundary conditions')
    need(len(s['results'])==h['cell_types']==246 and all(q['klayout_match'] and q['net_bijection'] for q in s['results'].values()),'leaf coverage')
    ram=s['results'][RAM]
    need(ram['devices']==r['SRAM22']['coverage']==99565 and ram['pins']==82 and ram['nets']==19572 and ram['mos_tied']==22514,'SRAM census')
    need(r['SRAM22']['native']+r['SRAM22']['details']['COREID NCM region re-extracted']+r['SRAM22']['details']['one-sided N warning matched']==99565,'SRAM recovery')
    need(r['standard_fets']==3944 and r['leaf_fets']==90 and h['cell_devices']==103602,'model inventory')
    cnt=Counter()
    for cell,inst,pins,ports,nc,groups,br in [(CORE,246683,1191691,22,391,70678,0),(TOP,8,40,887,0,347,2)]:
        z=v['by_circuit'][cell]
        a=z['expected'];w=z['summary']
        need((a['instances'],a['terminals'],a['external'],a['unconnected'])==(inst,pins,ports,nc),cell,'reference census')
        need(w['opens']==w['shorts']==w['missing']==0 and w['net_groups']==groups and w['deliberately_open']==nc,cell,'connectivity')
        need(sig(base/'verilog/gl'/(cell+'.v'))==a['gl_sha256'] and sig(base/'odb'/(cell+'.odb'))==a['odb_sha256'] and
             sig(d/'intents'/(cell+'.expected.gz'))==a['tsv_sha256'],cell,'gate, ODB or intent')
        stats=h['parent_stats'][cell]
        need(stats['instances']==inst-br and stats['terminals']==pins and stats['external']==ports and stats['opens_in_both']==nc and stats['passive_power_bridges']==br,cell,'hierarchical coverage')
        cnt.update(a['masters'])
    need(cnt[RAM]==13 and len(v['by_circuit'][CORE]['sram_ports'])==13,'SRAM instances')
    need(set(cnt)-set(s['results'])=={'vccd1_connection','vssd1_connection',CORE},'unexpected masters')
    n=sum(cnt[t]*q['devices'] for t,q in s['results'].items())
    need(n==h['total_expanded_devices'],'expanded device count')
    print('OK  hierarchical KLayout LVS,',n,'expanded devices, 13 SRAMs, no boundary opens or shorts')
    spice=load(d/'spice/spice-index.json')
    need(spice['gds']==g and sum(spice['expanded_devices'].values())==n,'derived SPICE coverage')
    need(sig(d/'spice'/(TOP+'.gds.spice.gz'))==spice['sha256'] and sig(d/'devices/geometry-devices.tsv.gz')==spice['master_tuples'],'CVC SPICE identity')
    need(len(spice['port_aliases'])==563 and len(spice['unused_edge_label_repetitions'])==22,'OpenFrame port identity')
    check_oeb(base,d/'oeb',spice)
