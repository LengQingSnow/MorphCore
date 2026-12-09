"""Apply only the hard connections expressed in the qualified tie-cell CDL."""

import hashlib
import json
from pathlib import Path
import sys


raw_intent, raw_physical, cdl, dest = map(Path, sys.argv[1:])
master = "sky130_fd_sc_hd__conb_1"
pairs = {frozenset(("VGND", "LO")), frozenset(("VPWR", "HI"))}
tokens=[]
active=False
for line in cdl.read_text().splitlines():
    fields=line.split()
    if not fields:
        continue
    if fields[0].lower()==".subckt":
        active=len(fields)>1 and fields[1]==master
    elif active and fields[0].lower()==".ends":
        break
    elif active and not fields[0].startswith("*"):
        assert fields[0][0].lower()=="r" and len(fields)==4 and fields[3].lower()=="short", fields
        tokens.append(frozenset(fields[1:3]))
assert set(tokens)==pairs and len(tokens)==2


def group(path):
    with path.open() as f:
        head=[]
        for line in f:
            fields=line.rstrip("\r\n").split("\t")
            if fields[0]=="CELL" and head:
                yield head
                head=[]
            head.append(fields)
        if head:
            yield head


parents={}


def relation(net):
    while net in parents:
        net=parents[net]
    return net


aliases=[]
for chunk in group(raw_intent):
    cell=chunk[0]
    if cell[0]!="CELL" or cell[2]!=master:
        continue
    pins={line[1]:line[2] for line in chunk[1:] if line[0]=="PIN"}
    for supply,signal in (("VGND","LO"),("VPWR","HI")):
        connected=pins[signal]
        supply_net=pins[supply]
        assert supply_net, (cell,pins)
        if connected and relation(connected)!=relation(supply_net):
            parents[relation(connected)]=relation(supply_net)
        aliases.append([cell[1],signal,connected,supply_net])
dest.mkdir(exist_ok=True)
with (dest/"intended-pins.tsv").open("w") as out:
    for chunk in group(raw_intent):
        cell=chunk[0]
        ties=cell[0]=="CELL" and cell[2]==master
        if ties:
            pins={line[1]:line[2] for line in chunk[1:] if line[0]=="PIN"}
        for line in chunk:
            if line[0]=="PIN" and ties:
                if line[1]=="LO": line[2]=pins["VGND"]
                if line[1]=="HI": line[2]=pins["VPWR"]
            if line[0] in {"PORT","PIN"} and line[2]:
                line[2]=relation(line[2])
            out.write("\t".join(line)+"\n")
renamed=0
with (dest/"physical-pins.tsv").open("w") as out:
    for chunk in group(raw_physical):
        is_tie=chunk[0][0]=="CELL" and chunk[0][1]==master
        for line in chunk:
            if is_tie and line[0]=="PIN" and frozenset(line[1].split(",")) in pairs:
                for pin in line[1].split(","):
                    out.write(f"PIN\t{pin}\t{line[2]}\n")
                renamed+=1
            else:
                out.write("\t".join(line)+"\n")
(dest/"tie-cdl-proof.json").write_text(json.dumps({
    "master":master,"reference_cdl_sha256":hashlib.sha256(cdl.read_bytes()).hexdigest(),
    "verified_short_pairs":[sorted(pair) for pair in tokens],"merged_physical_pin_labels_split":renamed,
    "instance_intended_equivalences":aliases,
},indent=2)+"\n")
