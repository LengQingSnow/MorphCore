#!/usr/bin/env python3
"""Read-only check of archived files and cross-references. No EDA rerun and no network."""
import sys,re,hashlib,json,argparse
from pathlib import Path
base=Path(__file__).resolve().parent
def require(ok,why):
    if not ok: raise SystemExit('FAIL  '+str(why))
def digest(f):
    h=hashlib.sha256()
    with f.open('rb') as fd:
        for block in iter(lambda:fd.read(1024*1024),b''):h.update(block)
    return h.hexdigest()
def content(f):
    return (base/f).read_text(encoding='utf-8')
def obj(f):return json.loads(content(f))
def check(path,want):
    f=(base/path).resolve()
    require(f.is_relative_to(base) and f.is_file(),str(path))
    require(want==digest(f),'hash mismatch '+str(path))
def main():
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument('--require-cf',action='store_true',help='In addition require a completed default cf-precheck run with an LVS verdict.')
    cfg=args.parse_args()
    print('Profile: OpenFrame local engineering release with KLayout independent LVS')
    if not __debug__:raise SystemExit('Run without -O')
    files={}
    for row in content('SHA256SUMS').splitlines():
        sig,rel=row.split('  ',1)
        require(rel not in files and rel!='SHA256SUMS' and re.fullmatch('[0-9a-f]{64}',sig),row)
        files[rel]=sig
        check(rel,sig)
    actual={q.relative_to(base).as_posix() for q in base.rglob('*') if q.is_file()}
    added=actual-set(files)-{'SHA256SUMS'}
    if added:print('Additional files outside the release manifest',sorted(added)[:10])
    print('OK  SHA256',len(files),'archived files')
    from check_evidence import verify
    verify(base)
    from validate_chain import validate_sources
    validate_sources(base,require,obj,check,files,content)
    import validate_replay
    validate_replay.verify(files,content,obj)
    a=obj('reports/integration/audit.json')
    top='gds/openframe_project_wrapper.gds'
    check(top,a['wrapper_gds_sha256'])
    check('support/physical_core/morphcore_soc.gds',a['core_gds_sha256'])
    for k in ['joint_antenna_violations','projected_antenna_violations','nonterminal_signal_ends','unmapped_clusters','opens','shorts','shell_drc_FEOL_BEOL_OFFGRID','sram_master_xor_nm2']:
        require(a[k]==0,k)
    require(a['physical_probes']==1236 and a['M4_M5_supply_endpoints']['core']==278 and a['rtl_odb_partition_match'],'assembly and power access')
    print('OK  wrapper, power landings and core hashes')
    g=obj('reports/cec/result.json')
    check('verilog/gl/signal_only/morphcore_soc.v',g['gate_sha256'])
    require(g['equivalent'] and g['matched_macros']==13 and g['matched_sequential_instances']==8381,'CEC')
    print('OK  CEC result for the archived signal netlist')
    s=obj('reports/timing/replay-summary.json')
    require(s['timing_electrical_pass'] and set(s['scenes'])=={'TT','SS','FF'},'STA')
    for c,r in s['scenes'].items():
        for mode in ['setup','hold']:
            require(r[mode+'_wns']>=0 and r[mode+'_tns']==0,c+' '+mode)
        require(all(r[k]==0 for k in ('max-violators','min-violators','electrical','extra')),c+' limits')
        print('OK ',c,'setup and hold WNS (ns)',r['setup_wns'],r['hold_wns'])
    period=float(re.search(r'create_clock .*?-period\s+([0-9.]+)',content('sdc/frame_timing.sdc'))[1])
    for stage,mode in [('rtl','rtl'),('gl','gl'),('signal','signal'),('sdf','gl')]:
        folder=Path('reports/dv')/stage
        dv=obj(folder/'result.json')
        require(dv['full_frame'] and dv['pass_all'] and dv['core_mode']==mode,'frame DV '+stage)
        require(dv['period_ps']==round(1000*period) and dv['dma_bytes']==36 and dv['credits']==2 and dv['uart_rx_block']==32,'workload '+stage)
        require(dv['gemm_signed']==[9,5,4,7,12,3,-2,35,-10,-24],'GEMM '+stage)
        if mode=='gl':require(dv['powered_core'],'power pins '+stage)
        if stage=='sdf':require(dv['timing']=='core-only SDF typ','SDF scope')
        for f,h in dv['outputs_sha256'].items():check(folder/f,h)
        for key,h in dv['inputs_sha256'].items():
            k=key.replace('<project>/','').replace('<dv>/','verilog/dv/')
            check(k,h)
        print('OK  full frame',stage,dv['cycles'],'cycles')
    cf=obj('reports/precheck/audit.json')
    require(cf['gds_sha256']==files[top],'precheck GDS identity')
    from validate_klayout import verify as verify_klayout
    verify_klayout(base)
    if cfg.require_cf:
        # Preserve the stricter channel. A local comparison never creates its records.
        require(cf['full_precheck_passed'] and cf['official_passed_as_requested'] and not cf['issues'],'local cf-precheck')
        require(len(cf['expected'])>=14 and all(cf['status'].get(k)=='pass' for k in cf['expected']),'precheck coverage')
        print('OK  cf-precheck',cf['tool_version'],len(cf['expected']),'checks')
        if cf['review_pending']:print('Read the accompanying review notes:',cf['review'])
        from validate_chain import require_default_lvs
        require_default_lvs(content,require)
    print('Verified recorded evidence only. See README.md for the operating assumptions and review notes.')
if __name__=='__main__':main()
