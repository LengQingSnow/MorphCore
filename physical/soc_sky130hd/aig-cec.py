"""Export a Yosys bit-ID network to collision-free BLIF and check every output with ABC."""
import collections
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys

def digest(path):
    h=hashlib.sha256()
    with Path(path).open("rb") as f:
        for data in iter(lambda: f.read(1<<20), b""):
            h.update(data)
    return h.hexdigest()

def objects(source, top, section):
    """Stream individual records from Yosys write_json, skipping netname metadata."""
    with gzip.open(source,"rt") as f:
        for line in f:
            if line.rstrip()=='    '+json.dumps(top)+': {': break
        else: raise ValueError("Missing top "+top)
        for line in f:
            if line.rstrip()=='      '+json.dumps(section)+': {': break
            if line.startswith('    }'): raise ValueError("Missing section "+section)
        for line in f:
            if line.startswith('      }'): return
            key_text,sep,opening=line.strip().rpartition(": ")
            if not sep or opening!="{": raise ValueError("Unexpected JSON item "+line[:100])
            key=json.loads(key_text)
            body=["{\n"]
            for inner in f:
                if inner.startswith("        }"):
                    body.append("}\n"); break
                body.append(inner)
            yield key,json.loads("".join(body))
        raise ValueError("Unterminated section "+section)

def export(source,top,side,enabled):
    net_ports=dict(objects(source,top,"ports"))
    ports={k:(v["direction"],len(v["bits"]),v.get("offset",0),v.get("upto",0)) for k,v in net_ports.items()}
    names=collections.defaultdict(list)
    used,driven=set(),set()
    masked = set()
    kinds = collections.Counter()
    def sig(bit):
        if type(bit) is int: return "n"+str(bit)
        if bit in ("0","1"): return "k"+bit
        raise ValueError(f"Unexpected logic value {bit!r}")
    def drive(bit):
        if type(bit) is not int or bit in driven: raise ValueError(f"Invalid or duplicate driver {bit}")
        driven.add(bit)
    for k,v in sorted(net_ports.items()):
        if v["direction"] not in ("input","output"): raise ValueError(f"Inout {k}")
        for i,b in enumerate(v["bits"]):
            names[v["direction"]].append((k,i,b))
    with Path("/tmp/"+side+".blif").open("w") as f:
        f.write(".model design\n.inputs "+" ".join("i"+str(i) for i,_ in enumerate(names["input"]))+"\n")
        f.write(".outputs "+" ".join("o"+str(i) for i,_ in enumerate(names["output"]))+"\n.names k0\n.names k1\n1\n")
        for i,(_,_,bit) in enumerate(names["input"]):
            drive(bit)
            f.write(f".names i{i} {sig(bit)}\n1 1\n")
        for _,c in objects(source,top,"cells"):
            kinds[c["type"]] += 1
            conn=c["connections"]
            def b(pin):
                bits=conn[pin]
                if len(bits)!=1: raise ValueError(f"{pin} in {c['type']}: {bits}")
                return bits[0]
            y=b("Y")
            drive(y)
            a=b("A")
            used.add(a)
            if c["type"]=="$_AND_":
                v=b("B")
                used.add(v)
                f.write(f".names {sig(a)} {sig(v)} {sig(y)}\n11 1\n")
            elif c["type"]=="$_NOT_":
                f.write(f".names {sig(a)} {sig(y)}\n0 1\n")
            else:
                raise ValueError(f"Unsupported cell {c['type']}")
        for i,(name,index,bit) in enumerate(names["output"]):
            used.add(bit)
            inst,sep,pin=name.rpartition(".")
            if enabled and pin=="D" and inst.lstrip("\\") in enabled:
                if index!=0: raise ValueError("Unexpected multibit D")
                masked.add(inst.lstrip("\\"))
                de=net_ports[inst+".DE"]["bits"][0]
                used.add(de)
                f.write(f".names {sig(de)} {sig(bit)} o{i}\n11 1\n")
            else:
                f.write(f".names {sig(bit)} o{i}\n1 1\n")
        f.write(".end\n")
    if missing:=used-driven-{"0","1"}:
        raise ValueError(f"Undriven bit IDs: {sorted(missing)[:15]}")
    labels={k:[(name,bit) for name,bit,_ in items] for k,items in names.items()}
    if masked != enabled: raise ValueError("Some expected enable-gated D pins are missing")
    return ports,labels,dict(kinds)

def main():
    folder=Path(sys.argv[1])
    top=sys.argv[2]
    gold=folder/"gold.json.gz";gate=folder/"gate.json.gz"
    enabled=set()
    tag="bit-id"
    if len(sys.argv)>3:
        if len(sys.argv)!=6 or sys.argv[3]!="--sampled-data": raise ValueError("pass --sampled-data LIBERTY REFERENCE_V")
        lib=Path(sys.argv[4]).read_text()
        cell=re.search(r'\bcell\s*\(\s*"?sky130_fd_sc_hd__edfxtp_1"?\s*\)\s*\{(.*?)(?=\bcell\s*\()',lib,re.S)
        if not cell or not re.search(r'next_state\s*:\s*"\(D&DE\)\s*\|\s*\(IQ&!DE\)"',cell[1]):
            raise ValueError("Expected rising-edge SKY130 enable semantics")
        if not re.search(r'\bclocked_on\s*:\s*"CLK"',cell[1]) or not re.search(r'\bff\s*\(\s*"IQ"',cell[1]):
            raise ValueError("Unexpected enable storage clock or Q state")
        text=Path(sys.argv[5]).read_text()
        enabled={match.lstrip("\\") for match in re.findall(r"^\s*sky130_fd_sc_hd__edfxtp_1\s+(\\?\S+)\s+\(",text,re.M)}
        if not enabled: raise ValueError("No enabled FFs")
        tag="sampled-data"
    port,labels,gold_kinds=export(gold,top,"gold",enabled)
    other,labels_b,gate_kinds=export(gate,top,"gate",enabled)
    assert port==other and labels==labels_b,"Nonidentical interface"
    binputs,boutputs=len(labels["input"]),len(labels["output"])
    with gzip.open(folder/"port-map.json.gz","wt") as f: json.dump(labels,f,separators=(",",":"))
    proc=subprocess.run(["yosys-abc","-c","cec -T 900 /tmp/gold.blif /tmp/gate.blif"],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (folder/(tag+"-abc.log")).write_text(proc.stdout)
    if "non-driven" in proc.stdout: raise ValueError("ABC added drivers")
    passed=proc.returncode==0 and re.search(r"Networks are equivalent\b",proc.stdout) is not None
    failed_outputs=[]
    for m in re.finditer(r"^Output o(\d+):",proc.stdout,re.M):
        failed_outputs.append(labels["output"][int(m[1])])
    result={"top":top,"gold_json_gz_sha256":digest(gold),"gate_json_gz_sha256":digest(gate),
            "enable_gated_d_pins":len(enabled),"ports":len(port),"input_bits":binputs,"output_bits":boutputs,"equivalent":passed,
            "aig_cells":[gold_kinds,gate_kinds],"counterexample_outputs":failed_outputs}
    (folder/(tag+"-result.json")).write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,indent=2),flush=True)
    if not passed: raise SystemExit(1)

if __name__=="__main__":
    main()
