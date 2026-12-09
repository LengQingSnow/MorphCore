"""Certify the combinational cones between matched storage cells in two physical netlists."""
import collections
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

soc_macro = "sram22_256x32m4w8"
sequential = re.compile(r"^sky130_fd_sc_hd__(?:s?df|edf|dl[rxst]|dlc|edl)")
instance = re.compile(r"^\s*(sky130_fd_sc_hd__\w+|sram22_256x32m4w8)\s+(\\?\S+)\s+\(", re.M)

def cells(text):
    found = {}
    for cell, name in instance.findall(text):
        if sequential.match(cell) or cell == soc_macro:
            name = name.lstrip("\\")
            if name in found:
                raise ValueError("Repeated storage instance " + name)
            found[name] = cell
    return found

def certify_sizes(gold, gate, libpath):
    if gold.keys() != gate.keys():
        raise ValueError(f"Storage instance names differ: {sorted(gold.keys() ^ gate.keys())[:8]}")
    changed=collections.Counter((kind,gate[name]) for name,kind in gold.items() if kind != gate[name])
    if not changed:
        return []
    lib=Path(libpath).read_text()
    def signature(kind):
        # These drive variants have one simple FF and only named scalar functional pins.
        start='    cell ("'+kind+'") {'
        body=lib.split(start,1)[1].split("\n    }",1)[0]
        if not re.search(r'^        ff \("IQ","IQ_N"\) \{',body,re.M):
            raise ValueError("Unrecognized FF "+kind)
        state=re.findall(r'^        ff \(([^\n]+?)\) \{\n(.*?)^        \}',body,re.M|re.S)
        pins={}
        for pin,attrs in re.findall(r'^        pin \("([^"]+)"\) \{\n(.*?)^        \}',body,re.M|re.S):
            pins[pin]=re.findall(r'^            (direction|function|three_state|state_function)\s*:\s*(.*?);',attrs,re.M)
        if len(state)!=1 or not pins or not any(("function",'"IQ"') in props for props in pins.values()):
            raise ValueError("Incomplete Liberty function "+kind)
        return state,pins
    rec=[]
    cmds=["read_liberty -ignore_miss_func "+libpath,"design -save cell_library"]
    for i,((a,b),count) in enumerate(sorted(changed.items())):
        if not re.fullmatch(r"sky130_fd_sc_hd__(?:dfxtp|dfrtp)_[124]",a) or a.rsplit("_",1)[0]!=b.rsplit("_",1)[0] or signature(a)!=signature(b):
            raise ValueError(f"Unverified storage substitution {a} -> {b}")
        cmds.extend(["design -load cell_library",f"equiv_make {a} {b} equiv_pair","hierarchy -top equiv_pair","async2sync","equiv_simple -seq 2","equiv_induct -seq 2","equiv_status -assert"])
        rec.append({"from":a,"to":b,"instances":count})
    Path("resized-ff.ys").write_text("\n".join(cmds)+"\n")
    subprocess.run(["yosys","-ql","resized-ff.log","resized-ff.ys"],check=True)
    Path("resized-ff.json").write_text(json.dumps(rec,indent=2)+"\n")
    return rec

def build(path, side, top, masters):
    fmt = " ".join(f"{top}/t:{m}" for m in sorted(masters))
    model_cmd = "read_verilog -sv /flow/platforms/sky130hd/work_around_yosys/formal_pdk.v"
    if os.getenv("LEC_CELL_MODEL") == "liberty":
        model_cmd = "read_liberty -ignore_miss_func /flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib\nread_verilog -sv -nooverwrite /flow/platforms/sky130hd/work_around_yosys/formal_pdk.v"
    proc = f"""read_verilog -lib /macro.v
{model_cmd}
read_verilog -sv {path}
hierarchy -check -top {top}
expose -evert {fmt}
hierarchy -top {top}
proc
flatten -noscopeinfo
rename -hide {top}/w:*
opt_clean -purge
opt -full
techmap
opt -fast
aigmap
opt_clean
check -assert
write_json /tmp/{side}.json
"""
    Path(f"{side}.ys").write_text(proc)
    subprocess.run(["yosys","-ql",f"{side}.log",f"{side}.ys"],check=True)
    tmp = Path(f"/tmp/{side}.json")
    with tmp.open("rb") as src, gzip.open(f"{side}.json.gz", "wb", compresslevel=2) as dst:
        shutil.copyfileobj(src, dst)
    tmp.unlink()

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def main():
    gold, gate, top, macro_count = sys.argv[1:5]
    a,b = [cells(Path(p).read_text()) for p in (gold,gate)]
    lib="/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
    resized=certify_sizes(a,b,lib)
    macro_count=int(macro_count)
    if sum(m==soc_macro for m in a.values()) != macro_count or len(a) <= macro_count:
        raise ValueError("Missing sequential cells or hard macros")
    for path,label,masters in ((gold,"gold",a),(gate,"gate",b)):
        build(path,label,top,set(masters.values()))
    args=[sys.executable,"/aig-cec.py",".",top]
    mode=os.getenv("LEC_DATA_MODE","raw")
    lib="/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
    if mode=="sampled":
        args.extend(["--sampled-data",lib,gold])
    elif mode!="raw":
        raise ValueError("Unsupported data comparison "+mode)
    cp=subprocess.run(args)
    tag="sampled-data" if mode=="sampled" else "bit-id"
    bit_result=json.loads(Path(tag+"-result.json").read_text())
    with gzip.open("port-map.json.gz","rt") as file:
        by_direction=json.load(file)
    ports={p for items in by_direction.values() for p,_ in items}
    pin_counts = collections.Counter(pin.rsplit(".",1)[0].lstrip("\\") for pin in ports if "." in pin)
    for name,kind in a.items():
        if pin_counts[name] < (8 if kind == soc_macro else 3):
            raise ValueError(f"Incomplete boundary on {name}: {pin_counts[name]} pin buses")
    result={
        "gold_sha256":sha(gold),"gate_sha256":sha(gate),
        "library_model":os.getenv("LEC_CELL_MODEL","functional Verilog"),
        "functional_library_sha256":sha("/flow/platforms/sky130hd/work_around_yosys/formal_pdk.v"),
        "library_sha256":sha("/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib" if os.getenv("LEC_CELL_MODEL")=="liberty" else "/flow/platforms/sky130hd/work_around_yosys/formal_pdk.v"),
        "top":top, "storage_masters":dict(collections.Counter(a.values())),
        "matched_sequential_instances":len(a)-macro_count,"matched_macros":macro_count,
        "port_buses_including_storage":len(ports),"input_bits":bit_result["input_bits"],
        "output_bits":bit_result["output_bits"],"aig_cells":bit_result["aig_cells"],
        "sequential_resizings_proven":resized,
        "comparison":mode,"enable_gated_d_pins":bit_result["enable_gated_d_pins"],
        "equivalent":bit_result["equivalent"] and cp.returncode==0,
    }
    Path("result.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,indent=2))
    if not result["equivalent"]:
        raise SystemExit(1)

if __name__=="__main__":
    main()
