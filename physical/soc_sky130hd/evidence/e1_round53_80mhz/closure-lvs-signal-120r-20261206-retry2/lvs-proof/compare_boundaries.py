"""Compare whole top-level net partitions terminal by terminal at the placed cell origins."""
from collections import Counter, defaultdict
from decimal import Decimal
import argparse
import gzip
import json
from pathlib import Path

def tsv(path):
    with path.open() as f:
        for l in f:
            yield l.rstrip("\r\n").split("\t")

def intended(path):
    cells = {}
    ports = {}
    for kind,*data in tsv(path):
        if kind == "TOP":
            top, dbu = data
        elif kind == "PORT":
            name,net = data
            ports[name] = net
        elif kind == "CELL":
            name,typ,orient,x,y = data
            key = (typ,orient,int(x),int(y))
            assert key not in cells, key
            pins = {}
            cells[key] = (name,pins)
        elif kind == "PIN":
            pin,net = data
            assert pin not in pins
            pins[pin] = net
    return top, int(dbu), cells, ports

orientations = {"r0":"R0","r90":"R90","r180":"R180","r270":"R270",
                "m0":"MX","m90":"MY","m45":"MXR90","m135":"MYR90"}

def extracted(path, dbu):
    cells = {}
    named = defaultdict(list)
    vias = 0
    probes = 0
    top_devices=[]
    top_device_count=None
    for kind,*data in tsv(path):
        if kind == "TOP":
            top, = data
        elif kind == "TOP_DEVICE_COUNT":
            top_device_count=int(data[0])
        elif kind == "TOP_DEVICE":
            top_devices.append(data)
        elif kind == "NAMED":
            name,cluster = data
            named[name].append(cluster)
        elif kind == "CELL":
            typ,trans = data
            orient,scale,xy = trans.split()
            assert scale == "*1", trans
            x,y = [Decimal(c) * dbu for c in xy.split(",")]
            assert x==int(x) and y==int(y), trans
            key = (typ,orientations[orient],int(x),int(y))
            pins = {}
            if typ.startswith("VIA_"):
                vias += 1
                continue
            assert key not in cells,key
            cells[key] = pins
        elif kind == "PROBE":
            pin,cluster,circuit,xy = data
            # Probe results must reach this TOP circuit. IDs in child circuits
            # have an independent namespace. Enforce consistency if the named
            # subcircuit pin also appears.
            assert circuit == top and cluster and xy,(key,data)
            if pin in pins: assert pins[pin] == cluster
            pins[pin]=cluster
            probes += 1
        elif kind == "PIN":
            pin,cluster = data
            # Raw extraction can also generate unnamed physical access pins.
            if not pin and not typ.startswith("VIA_"): raise ValueError(f"Unexpected unnamed boundary terminal at {key}")
            if pin:
                if pin in pins: assert pins[pin]==cluster,(key,pin)
                pins[pin] = cluster
    assert top_device_count==len(top_devices), "Raw extraction lacks the top-device inventory"
    return top, cells, named, vias, probes, top_devices

def compact(table):
    return {k:sorted(v) for k,v in table.items() if len(v)>1}

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("folder",type=Path)
    parser.add_argument("--physical",type=Path)
    parser.add_argument("--out",default="wire-partition.json")
    parser.add_argument("--fault",action="store_true")
    parser.add_argument("--expect-physical-short",action="store_true")
    args=parser.parse_args()
    p=args.folder
    top,dbu,ref,ports=intended(p/"intended-pins.tsv")
    ptop,act,named,vias,probes,top_devices=extracted(args.physical or p/"physical-pins.tsv",dbu)
    assert top==ptop
    classes=Counter()
    absent=Counter()
    extra=Counter()
    expected_to_actual=defaultdict(set)
    actual_to_expected=defaultdict(set)
    assignments={}
    ignored_unconnected=[]
    missing_names=[]
    samples=defaultdict(list)
    masters=defaultdict(Counter)
    discrepancies=[]
    def compare(name,expect,physical):
        if not expect:
            ignored_unconnected.append([name,physical])
            if physical: assignments[name]=["",physical]
            return
        if physical:
            assignments[name]=[expect,physical]
            expected_to_actual[expect].add(physical)
            actual_to_expected[physical].add(expect)
            if len(samples[physical])<5: samples[physical].append([name,expect])
        else:
            missing_names.append(name)
    for name,net in ports.items():
        matches=named.get(name,[])
        compare("PORT/"+name,net,matches[0] if len(matches)==1 else "")
    faulty=[]
    macro_pins={}
    for k,(name,pins) in ref.items():
        master=k[0]
        classes[master]+=1
        if k not in act:
            absent[master]+=1
            continue
        placed=act[k]
        pin_ref=dict(pins)
        if master=="sram22_256x32m4w8":
            assert len(pin_ref)==82 and pin_ref["vdd"]=="VDD" and pin_ref["vss"]=="VSS"
            macro_pins[name]={pin:[n,placed.get(pin)] for pin,n in sorted(pin_ref.items())}
        if args.fault and master=="sram22_256x32m4w8" and not faulty and pin_ref["din[0]"]!=pin_ref["din[1]"]:
            assert pin_ref["din[0]"]!=pin_ref["din[1]"]
            faulty=[name+"/din[0]",pin_ref["din[0]"],pin_ref["din[1]"]]
            pin_ref["din[0]"]=pin_ref["din[1]"]
        for pin,net in pin_ref.items():
            term=f"{name}/{pin}"
            if net and pin not in placed:
                masters[master]["unexposed/"+pin]+=1
            compare(term,net,placed.get(pin))
        for pin in placed.keys()-pins.keys():
            extra[master+"/"+pin]+=1
    surplus=Counter(k[0] for k in act.keys()-ref.keys())
    if top=="morphcore_soc":
        assert {"VDD","VSS"}<=ports.keys() and ports["VDD"]=="VDD" and ports["VSS"]=="VSS"
    opens=compact(expected_to_actual)
    shorts=compact(actual_to_expected)
    for n,c in assignments.items():
        if not c[0] and c[1] in actual_to_expected:
            discrepancies.append([n,c[1],sorted(actual_to_expected[c[1]])])
    floating_clusters=defaultdict(list)
    for term,cluster in ignored_unconnected:
        if cluster: floating_clusters[cluster].append(term)
    for cluster,terms in floating_clusters.items():
        if len(terms)>1: discrepancies.append(["short between nominally open pins",cluster,terms])
    digest=dict(top=top,positions_in_odb=len(ref),positions_in_physical=len(act),via_occurrences=vias,bulk_pin_coordinate_probes=probes,top_devices_outside_qualified_cells=top_devices,
                sram_ports=macro_pins,explicit_external_supplies=sorted(set(ports) & {"VDD","VSS"}),
                external_port_count=len(ports),expected_instance_terminals=sum(len(pp) for _,pp in ref.values()),
                physically_assigned_terminals=len(assignments),distinct_intended_nets=len(expected_to_actual),
                physical_clusters=len(actual_to_expected),missing_cells=absent,unexpected_cells=surplus,
                missing_or_ambiguous_terminals=len(missing_names),missing_examples=missing_names[:10],
                missing_by_master=masters,extra_named_pins=extra,
                expected_unconnected=len(ignored_unconnected),unexpectedly_connected=discrepancies,
                opens=opens,shorts=shorts,short_examples={k:samples[k] for k in shorts},
                changed_oracle_pin=faulty,instances_by_master=classes)
    (p/args.out).write_text(json.dumps(digest,indent=2)+"\n")
    print(json.dumps({k:digest[k] for k in ("top","positions_in_odb","positions_in_physical","external_port_count","expected_instance_terminals","physically_assigned_terminals","distinct_intended_nets","physical_clusters","missing_cells","unexpected_cells","missing_or_ambiguous_terminals","missing_by_master","extra_named_pins","expected_unconnected","opens","shorts")},indent=2)[:5400])
    if args.fault:
        assert faulty and (opens or shorts), digest
    elif args.expect_physical_short:
        bridge=json.loads((p/"bridge-geometry.json").read_text())
        target=set(bridge["target_nets"])
        assert len(target)==2 and any(target<=set(nets) for nets in shorts.values()), "Targeted physical SRAM data-pin bridge was not detected"
    else:
        assert not (absent or surplus or missing_names or extra or opens or shorts or discrepancies or top_devices), "Top-level physical connectivity differs"
    return digest

if __name__=="__main__":
    main()

