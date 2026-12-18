"""Map the simulation sweep into 2-D NLDM. No load or delay overrides in STA."""
from pathlib import Path
import csv,math,sys,json
d=Path(__file__).resolve().parent
def lib(tag,V,T,kind):
 fn=Path(sys.argv[1])/(tag+'.csv')
 assert fn.is_file(), fn
 raw=fn.read_text()
 assert raw==(d/f'{tag}.csv').read_text(), 'Table mismatch'
 rr=[{k:float(v) for k,v in r.items()} for r in csv.DictReader(raw.splitlines())]
 idx={(r['slew'],r['load']):r for r in rr}
 u,v=[sorted({r[k] for r in rr}) for k in ['slew','load']]
 assert len(idx)==len(rr)==len(u)*len(v)==72
 for r in rr:
  for m,z in r.items():
   assert math.isfinite(z) and z>0,(m,z)
  assert r['rise_transition_10_90']>r['rise_transition'] and r['fall_transition_10_90']>r['fall_transition']
 def avg(k):return sum(r[k] for r in rr)/len(rr)
 def top(k):return max(r[k] for r in rr)
 def fmt(q):return '"'+', '.join('%.9f'%z for z in q)+'"'
 def table(n,k,t):
  return '        '+n+' ('+t+') {\n          values (\\\n'+', \\\n'.join('            '+fmt([idx[i,j][k] for j in v]) for i in u)+');\n        }\n'
 def template(group,name):
  return f'''  {group} ({name}) {{
    variable_1 : {"input_transition_time" if group=="power_lut_template" else "input_net_transition"};
    variable_2 : total_output_net_capacitance;
    index_1 ({fmt(u)});
    index_2 ({fmt(v)});
  }}
'''
 name='morph_leaf_x32'
 s=f'''/* MorphCore engineering characterization. SKY130A extracted RC with ngspice. */
library (morph_leaf_{tag}) {{
  delay_model : table_lookup;
  time_unit : "1ns";
  voltage_unit : "1V";
  current_unit : "1mA";
  leakage_power_unit : "1nW";
  capacitive_load_unit (1,pf);
  nom_voltage : {V};
  nom_temperature : {T};
  nom_process : 1;
  input_threshold_pct_rise : 50;
  input_threshold_pct_fall : 50;
  output_threshold_pct_rise : 50;
  output_threshold_pct_fall : 50;
  slew_lower_threshold_pct_rise : 20;
  slew_upper_threshold_pct_rise : 80;
  slew_lower_threshold_pct_fall : 20;
  slew_upper_threshold_pct_fall : 80;
  slew_derate_from_library : 1;
  default_max_transition : 1.5;
  voltage_map (VPWR, {V});
  voltage_map (VGND, 0);
  operating_conditions ({tag}) {{ process : 1; voltage : {V}; temperature : {T}; }}
  default_operating_conditions : {tag};
'''+template('lu_table_template','tm')+template('power_lut_template','pw')+f'''
  cell ({name}) {{
    area : {25.30*2.72:.6f};
    dont_use : true;
    cell_leakage_power : {0.5*(avg('leak0')+avg('leak1')):.9f};
    pg_pin (VPWR) {{ pg_type : primary_power; voltage_name : VPWR; }}
    pg_pin (VGND) {{ pg_type : primary_ground; voltage_name : VGND; }}
    pg_pin (VPB) {{ pg_type : nwell; voltage_name : VPWR; }}
    pg_pin (VNB) {{ pg_type : pwell; voltage_name : VGND; }}
    leakage_power () {{ when : "!A"; value : {avg('leak0'):.9f}; }}
    leakage_power () {{ when : "A"; value : {avg('leak1'):.9f}; }}
    pin (A) {{
      direction : input;
      related_power_pin : "VPWR";
      related_ground_pin : "VGND";
      max_transition : 0.60;
      capacitance : {max(top('rise_cin'),top('fall_cin')):.9f};
      rise_capacitance : {top('rise_cin'):.9f};
      fall_capacitance : {top('fall_cin'):.9f};
    }}
    pin (X) {{
      direction : output;
      function : "A";
      related_power_pin : "VPWR";
      related_ground_pin : "VGND";
      max_capacitance : 0.36;
      timing () {{
        related_pin : "A";
        timing_sense : positive_unate;
        timing_type : combinational;
'''+''.join(table(k,k,'tm') for k in ('cell_rise','cell_fall','rise_transition','fall_transition'))+'''      }
      internal_power () {
        related_pin : "A";
'''+''.join(table(a+'_power',a+'_energy','pw') for a in ('rise','fall'))+'''      }
    }
  }
}
'''
 assert s==(d.parent.parent/'lib'/f'{name}_{tag}.lib').read_text(), 'Library mismatch'
 for load in [.22,.33,.38]:
  print(tag,load,'max_10to90',max(idx[i,load][dr+'_transition_10_90'] for i in u for dr in ('rise','fall')))
for spec in [('SS',1.6,100,'ss'),('TT',1.80,25,'tt'),('FF',1.95,-40,'ff')]:lib(*spec)
