"""Independent checks of macro provenance and the raw per-corner timing evidence.
All operations are local and read-only. Python 3.10+ with the standard library.
"""
from pathlib import Path
from xml.etree import ElementTree as ET
import hashlib
import json
import math
import re


def require(condition, why):
    if not condition:
        raise ValueError(why)


def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for data in iter(lambda: f.read(1 << 20), b''):
            h.update(data)
    return h.hexdigest()


def load(path):
    return json.loads(path.read_text(encoding='utf8'))


def check_lvs(folder, prefix, pins):
    c = load(folder/(prefix+'-compare.json'))[-1]
    require(len(c['pins'][0]) == pins and c['pins'][0] == c['pins'][1], prefix+' pin comparison')
    require(not any(c.get(s) for s in ('badnets', 'badelements', 'properties')), prefix+' LVS details')
    require(c['nets'][0] == c['nets'][1] and dict(c['devices'][0]) == dict(c['devices'][1]), prefix+' devices')
    text = (folder/(prefix+'-compare.log')).read_text(encoding='utf8')
    require(text.count('Final result: Circuits match uniquely.') == 1, prefix+' LVS verdict')


def check_drc(path):
    d = ET.parse(path)
    require(d.find('items') is not None and len(d.findall('.//category'))>100, 'Rule coverage '+str(path))
    require(not d.findall('.//item'), 'DRC markers '+str(path))


def verify_sram(root, gds):
    s = root/'support/sram22'
    audit = load(s/'variant_audit.json')
    require(digest(gds) == audit['derivative'] ==
            'fe185030833f88095b789c00b8ad80cb3ae79ece87f14c7403b8cc927a6afccc', 'SRAM GDS identity')
    require(audit['difference_from_DRC_layout_nm2'] == audit['unexpected_changes'] == 0, 'SRAM masks')
    require(len(audit['layers']) == 40 and audit['top_labels'] == 1480, 'SRAM mask/label count')
    require(all(q['removed_nm2']==q['xor_nm2_vs_checked_flat']==0 for q in audit['layers']), 'SRAM mask difference')
    delta = [(q['layer'], q['added_nm2']) for q in audit['layers'] if q['added_nm2']]
    require(delta == [([125,44],101200)], 'SRAM changed layers')
    edits = load(s/'sram22_u0.json')
    require(edits['candidate'] == audit['flattened'] and len(edits['added']) == 46, 'SRAM edit count')
    require(all(x2-x1==110 and y2-y1==20 for x1,y1,x2,y2 in edits['added']), 'SRAM marker dimensions')
    require(digest(s/'sram22_u0.lyrdb') == audit['final_report'], 'SRAM DRC report')
    check_drc(s/'sram22_u0.lyrdb')
    check_lvs(s,'ram',82)
    info = load(s/'terminal_audit.json')
    require(info['sram_reference_sha256'] == digest(root/'spi/lvs/sram22_256x32m4w8.physical.spice'),
            'SRAM transistor reference')
    require(info['warning_histogram_equal_to_tied_source_drain_extraction'], 'SRAM feedback')


def verify_macros(root):
    verify_sram(root,root/'support/sram22/sram22_256x32m4w8.gds')
    leaf = root/'support/morph_leaf_x32'
    for path in ['lef/morph_leaf_x32.lef','verilog/gl/morph_leaf_x32.v','spi/lvs/morph_leaf_x32.spice']:
        require(digest(leaf/Path(path).name) == digest(root/path), 'Leaf view disagrees with '+path)
    check_lvs(leaf,'leaf',6)
    check_drc(leaf/'leaf.lyrdb')
    require('CELL_DRC_COUNT 0' in (leaf/'magic.log').read_text(encoding='utf8').splitlines(), 'Leaf Magic DRC')


def verify_raw(log, folder, prefix, recorded):
    text = log.read_text(encoding='utf8')
    found = []
    for line in text.splitlines():
        if not line.startswith('B01_METRICS '+prefix+' '):
            continue
        _,_,corner,*fields = line.split()
        found.append(corner)
        vals = dict(x.split('=',1) for x in fields)
        for term in ['setup_wns','setup_tns','hold_wns','hold_tns']:
            value = float(vals[term])
            require(math.isfinite(value) and value == recorded[corner][term], corner+' '+term+' raw STA mismatch')
        for kind in ['electrical','extra','max-violators','min-violators']:
            rpt = (folder/f'{prefix}-{corner}-{kind}.rpt').read_text(encoding='utf8')
            require(rpt.count('(VIOLATED)') == recorded[corner][kind], corner+' '+kind+' count mismatch')
    require(found==['TT','SS','FF'], 'missing or repeated STA scene')
    m = re.findall(r'^ANNOTATION_AUDIT reported=(\d+) checked=(\d+) partial=0 connected_unannotated=0$', text,re.M)
    require(len(m)==1 and m[0][0]==m[0][1], 'parasitic annotation')
    require('[ERROR' not in text, 'timing replay stopped with errors')


def verify_contacts(root, data, joint):
    import csv
    meta = load(root/'reports/integration/audit.json')
    require(data['gds_sha256']==meta['wrapper_gds_sha256'], 'wrong connectivity layout')
    require(data['boundary_labels']==913 and data['physical_probes']==1236 and
            data['distinct_electrical_groups']==data['extracted_clusters']==348 and
            not data['opens'] and not data['shorts'] and not data['unprobed_clusters'],
            'wrapper connectivity')
    pairs=data['signal_contacts']
    with (root/'verilog/dv/pin-map.csv').open(encoding='utf8', newline='') as fin:
        rows=[r for r in csv.DictReader(fin) if r['macro_port'] not in ('VDD','VSS')]
    require(len(rows)==len(pairs)==20 and set(pairs)=={r['macro_port'] for r in rows},'core signal count')
    for r in rows:
        n=r['macro_port']
        net='rst_buf_n' if n=='rst_ni' else r['wrapper_port']
        got=pairs[n]
        require(got['net']==net and got['layer']==67+int(r['layer'][-1])
                and got['overlap_nm2']>0, 'terminal mismatch or open '+n)
    require(pairs['uart_tx_o']['overlap_nm2']==20300,'uart_tx_o contact evidence')
    require(data['core_contacts']['met5']['nets']=={'vccd1':138,'vssd1':140},'power contacts')
    entries=joint.split('Net: ')[1:]
    expected={r['wrapper_port'] for r in rows if r['wrapper_port'].startswith('gpio_in')}|{'resetb_l','rst_buf_n'}
    require('VIOLATED' not in joint and len(entries)==12 and
            {s.splitlines()[0].strip() for s in entries}==expected and
            all('Pin:' in s and 'Layer:' in s for s in entries), 'joined antenna path coverage or violation')


def verify(root):
    q = root/'reports/integration'
    verify_contacts(root,load(q/'connectivity.json'),(q/'joint_antenna.rpt').read_text(encoding='utf8'))
    print('OK  GDS probes, 20 core terminal overlaps and 12 joined antenna paths')
    verify_macros(root)
    d = root/'reports/timing'
    verify_raw(d/'replay.log',d,'replay',load(d/'replay-summary.json')['scenes'])
    print('OK  SRAM variant, custom leaf, raw STA reports and parasitic annotation')


if __name__ == '__main__':
    verify(Path(__file__).resolve().parent)
