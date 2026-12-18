"""Match the actual inputs of the local physical, formal and extracted timing runs."""
import csv, hashlib, re
from pathlib import Path

def validate_sources(base,require,obj,check,files,content):
    core='morphcore_soc'
    top='openframe_project_wrapper'
    views={e:f'{e}/{core}.{e}' for e in ('def','odb','spef','sdc')}
    views.update({'gds':f'support/physical_core/{core}.gds','v':f'verilog/gl/signal_only/{core}.v',
                  'pg.v':f'verilog/gl/functional_pg/{core}.v','all.pg.v':f'verilog/gl/{core}.v'})
    def identified(path,sig):
        require(files.get(str(path))==sig and sig,str(path)+' identity mismatch')
    lines=content('reports/physical/6_final.sha256').splitlines()
    exported={}
    for row in lines:
        h,filename=row.split(None,1)
        require(filename.startswith('6_final.'),filename)
        ext=filename.removeprefix('6_final.')
        identified(views[ext],h)
        exported[ext]=h
    require(set(exported)==set(views),'core export coverage')
    route=obj('reports/physical/route.json')
    for k,e in [('final_odb_sha256','odb'),('final_gds_sha256','gds')]:
        require(route[k]==exported[e],k)
    for k,q in [('route_report_sha256','route.drc.rpt'),('source_log_sha256','detailed_route.log'),('export_log_sha256','export.log')]:
        identified('reports/physical/'+q,route[k])
    require(route['iterations'][-1]['drc']==route['drc']==route['antenna_after_fill']==0,'DRT or antenna')
    require(route['connected'] and route['power_grid']=={'VDD':1,'VSS':1},'power/signal connectivity')
    for row in content('reports/integration/inputs.sha256').splitlines():
        h,q=row.split(None,1)
        if q.startswith('/core/6_final.'):identified(views[q.removeprefix('/core/6_final.')],h)
    pins=obj('reports/integration/pinout.json')
    identified('support/pinout/openframe_project_wrapper.golden.def',pins['golden_sha256'])
    identified('verilog/rtl/'+top+'.v',pins['rtl_sha256'])
    identified('def/'+top+'.def',pins['wrapper_def_sha256'])
    require(pins['position_match'] and pins['rtl_ports_in_order'] and pins['distinct_rectangles']==913,'port template')
    keys=set()
    for row in content('reports/integration/outputs.sha256').splitlines():
        h,q=row.split(None,1)
        if q.startswith(top+'.') and q!=top+'.hier.gds':
            ext=q.removeprefix(top+'.')
            path='verilog/gl/' if ext=='v' else ext+'/'
            identified(path+q,h)
            keys.add(ext)
        elif q==core+'.lef':identified('lef/'+q,h)
        elif 'reports/integration/'+q in files:identified('reports/integration/'+q,h)
    require(keys=={'gds','v','def','spef','odb','lef'},'wrapper export coverage')
    print('OK  filled core, DRT and wrapper exports')
    for path,h in obj('reports/timing/replay-inputs.json')['inputs'].items():identified(path,h)
    leaves=list(csv.DictReader(content('reports/timing/replay-leaf-qualification.csv').splitlines()))
    for c in ['SS','TT','FF']:
        rows=[i for i in leaves if i['scene']==c]
        require(len(rows)==len({i['pin'] for i in rows})==26 and all(i['pass_screen']=='True' for i in rows),c+' leaf screen')
    print('OK  timing inputs, characterized SRAM clock and reset drivers')
    cec=obj('reports/cec/result.json')
    identified('support/cec/1_synth.v',cec['gold_sha256'])
    sources={'aig-cec.py','routed-cec.py','1_synth.v','sram22_256x32m4w8.v'}
    for row in content('reports/cec/input.sha256').splitlines():
        h,q=row.split(None,1)
        f='sram22_256x32m4w8.v' if q=='/macro.v' else Path(q).name
        if f in sources:
            identified('support/cec/'+f,h)
            sources.remove(f)
        else:require(cec['gate_sha256']==h,'unexpected CEC input')
    require(not sources,'missing formal reference')
    cell=(base/'support/cec/formal_pdk.v').read_bytes()+(base/'verilog/gl/morph_leaf_x32.v').read_bytes()
    require(hashlib.sha256(cell).hexdigest()==cec['functional_library_sha256'],'formal cell models')
    require((base/'support/cec/sram22_256x32m4w8.v').read_text(encoding='utf8')==(base/'support/sram22/sram22_256x32m4w8.v').read_text(encoding='utf8'),'SRAM ports')
    print('OK  CEC reference, models and scripts')
    lvs=obj('reports/precheck/lvs-inputs.json')
    require(not lvs['config_only'] and not lvs['resolved'].get('LVS_IGNORE','').strip(),'LVS source mode')
    used=set()
    for path,h in lvs['sha256'].items():
        if not path.startswith('/tmp/project/'):continue
        rel=path.removeprefix('/tmp/project/')
        identified(rel,h)
        used.add(rel)
    expected={'lvs/'+top+'/lvs_config.json','verilog/gl/'+top+'.v','verilog/gl/'+core+'.v',
              'verilog/gl/vccd1_connection.v','verilog/gl/vssd1_connection.v',
              'spi/lvs/morph_leaf_x32.spice','spi/lvs/sram22_256x32m4w8.physical.spice'}
    require(used>=expected,'missing project LVS inputs '+str(expected-used))
    print('OK  source configuration, SPICE and powered netlists')

def require_default_lvs(content,require):
    lvslog=content('reports/precheck/outputs/reports/lvs.report')
    require(lvslog.count('Final result: Circuits match uniquely.')==1,'LVS unique match')
    print('OK  source configuration, SPICE, powered netlists and LVS match')

def validate(base,require,obj,check,files,content):
    validate_sources(base,require,obj,check,files,content)
    require_default_lvs(content,require)
