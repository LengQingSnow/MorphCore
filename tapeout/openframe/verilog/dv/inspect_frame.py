#!/usr/bin/env python3
"""Inspect the pinned top, its pad ring, and the 44 static wrapper controls."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import re
from collections import Counter

HERE = Path(__file__).resolve().parent
FRAME = HERE/"models/caravel/gl"
WRAPPER = HERE.parent/"rtl/openframe_project_wrapper.v"
RECORDS = HERE/"frame_manifest.json"


def need(ok, msg):
    if not ok:
        raise ValueError(msg)


def named(body):
    return {port: signal.strip() for port, signal in re.findall(r"\.(\w+)\s*\(([^()]*)\)",body)}


def instances(path):
    pattern = r"(?ms)^  (\w+)\s+(\S+)\s*\((.*?)^\s*\);"
    return [(cell, inst.lstrip("\\"), named(body)) for cell,inst,body in
            re.findall(pattern,path.read_text(encoding="utf8"))]



def check_wrapper(path, gpios):
    """Compare every scalar tie and every end point in an OpenDB export."""
    text = path.read_text(encoding="utf8")
    anchors = {cell:named(body) for cell,body in re.findall(
        r"(?:morphcore_soc|sky130_fd_sc_hd__buf_16)\s+(\w+)\s*\((.*?)\);",text,re.S)}
    expected = {"A":"resetb_l","X":"rst_buf_n","VPWR":"vccd1","VPB":"vccd1",
                "VGND":"vssd1","VNB":"vssd1"}
    need(anchors.get("u_resetbuf")==expected, "GL reset buffer or its supplies changed")
    expected_core = {"VDD":"vccd1","VSS":"vssd1","clk_i":"gpio_in[0]","rst_ni":"rst_buf_n",
                     "uart_rx_i":"gpio_in[37]","uart_tx_o":"gpio_out[40]",
                     "gpio_i":"{"+",".join(f"gpio_in[{k}]" for k in (8,7,6,39,5,36,3,2))+"}",
                     "gpio_o":"{"+",".join(f"gpio_out[{k}]" for k in range(16,8,-1))+"}"}
    got = {k:re.sub(r"\s+","",v) for k,v in anchors["mprj"].items()}
    need(got==expected_core,f"GL MorphCore pin routing mismatch: {got}")
    expected_ties = {}
    for pin in gpios:
        n = pin["gpio"]
        drive = pin["DM"]
        values = dict(dm0=int(drive[2]),dm1=int(drive[1]),dm2=int(drive[0]),
                      oeb=pin["OE_N"],inp_dis=pin["INP_DIS"],analog_en=0,analog_pol=0,
                      analog_sel=0,slow_sel=0,vtrip_sel=0,holdover=0,ib_mode_sel=0)
        if pin["mode"]!=4:
            values["out"] = int(pin["mode"]==3)
        for signal,value in values.items():
            expected_ties[f"gpio_{signal}[{n}]"] = f"gpio_loopback_{'one' if value else 'zero'}[{n}]"
    ties = re.findall(r"\bassign\s+(gpio_\w+\[\d+\])\s*=\s*([^;]+);",text)
    need(len(ties)==len(expected_ties)==563, f"Expected 563 ties in the ODB wrapper, got {len(ties)}")
    mismatches = set(expected_ties.items()).symmetric_difference(ties)
    need(not mismatches, f"GL pad tie mismatches: {sorted(mismatches)[:6]}")
    cells = re.findall(r"sky130_fd_sc_hd__(fill_\d+|tapvpwrvgnd_\d+)\s+(\w+)\s*\((.*?)\);",text,re.S)
    for kind, instance, body in cells:
        rails = named(body)
        need(rails.get("VPWR")=="vccd1" and rails.get("VGND")=="vssd1" and
             all(rails[key]==expected[key] for key in rails), "Supply mismatch on "+instance)
    print("WRAPPER_GATE_PASS ties=563 dynamic_outputs=9 reset_buffer=1 physical_cells="+str(len(cells))+
          " sha256="+hashlib.sha256(path.read_bytes()).hexdigest())

def inspect():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--wrapper",type=Path,help="check a powered OpenDB wrapper export")
    parser.add_argument("--emit",action="store_true",help="regenerate frame inventory files")
    args = parser.parse_args()
    rtl = HERE.parent/"rtl/morphcore_soc.v"
    need(hashlib.sha256(rtl.read_bytes()).hexdigest()=="b097cef1059dd70f1dbe7197ef28c24a38700e9ed97b3c16117c52d010c4b3d2",
         "Frozen sv2v release hash mismatch")
    block = rtl.read_text().split("module morphcore_boot_rom (",1)[1].split("endmodule",1)[0]
    entries = re.findall(r"12'd(\d+): data_o <= 32'h([a-fA-F0-9]{8});",block)
    need(len(entries)==len(dict(entries)) and "default: data_o <= 0;" in block, "Boot ROM format")
    image = bytearray(4288)
    for index,word in entries:
        offset = 4 * int(index)
        need(offset<len(image),"ROM index overflow")
        image[offset:offset+4] = int(word,16).to_bytes(4,"little")
    need(hashlib.sha256(image).hexdigest()=="35ed2505a28c70f10bf8c8c295e1158d87a166d9b169083b4ee4cfdfb8949256",
         "Reconstructed ROM differs from the frozen soc.bin")
    print("BOOT_ROM_PASS bytes=4288 sha256="+hashlib.sha256(image).hexdigest())
    src = FRAME/"chip_io_openframe.v"
    caravel = FRAME/"caravel_openframe.v"
    frame_top = instances(caravel)
    need([cell for cell,_,_ in frame_top] == ["chip_io_openframe","openframe_project_wrapper"],"unexpected frame")
    pad_conn, user_conn = (inst[2] for inst in frame_top)
    frame = instances(src)
    counts = Counter(cell for cell,_,_ in frame)
    need(counts["sky130_ef_io__gpiov2_pad"]==44 and counts["constant_block"]==45,
         "unexpected GPIO or constant source count")
    need(counts["sky130_fd_io__top_xres4v2"]==1, "XRES pad missing")
    wrapper = WRAPPER.read_text(encoding="utf8")
    pads = re.findall(r"CF_gpio_config\s*#\(\.MODE\(3'd(\d)\)\)\s*u_pad_(\d+)\s*\((.*?)\);",wrapper,re.S)
    need(len(pads)==44, "expected 44 CF_gpio_config instances")
    modes = {}
    cf = {}
    for mode, pad, body in pads:
        n = int(pad)
        net = named(body)
        expect = 1 if n in (0,2,3,5,6,7,8,36,39) else 3 if n==37 else 4 if n==40 or 9<=n<=16 else 0
        need(int(mode)==expect, f"bad mode on GPIO {n}")
        for pin,port in (("gpio_one","gpio_loopback_one"),("gpio_zero","gpio_loopback_zero"),
                         ("gpio_out_val","gpio_out"),("gpio_oeb_out","gpio_oeb"),
                         *((s,s) for s in ("gpio_in","gpio_inp_dis","gpio_analog_en","gpio_analog_sel",
                           "gpio_analog_pol","gpio_ib_mode_sel","gpio_vtrip_sel","gpio_slow_sel","gpio_holdover"))):
            need(net[pin]==f"{port}[{n}]",f"GPIO {n} {pin} net mismatch")
        need(net["gpio_dm"].replace(" ","") == "{"+",".join(f"gpio_dm{i}[{n}]" for i in (2,1,0))+"}",
             f"GPIO {n} drive-mode bit order")
        modes[n],cf[n] = expect, net
    with (HERE/"pin-map.csv").open(encoding="utf-8-sig",newline="") as f:
        pin_table = list(csv.DictReader(f))
    for entry in pin_table:
        pin, signal = entry["macro_port"], entry["wrapper_port"]
        m = re.fullmatch(r"gpio_(in|out)\[(\d+)\]",signal)
        if m:
            need(cf[int(m[2])]["io_"+m[1]]==pin,"Pin table disagrees for "+signal)
        elif pin=="rst_ni":
            need(signal=="resetb_l" and ".rst_ni(rst_buf_n)" in wrapper,"Reset endpoint")
            buffer = re.search(r"sky130_fd_sc_hd__buf_16\s+u_resetbuf\s*\((.*?)\);",wrapper,re.S)
            reset_pins = {"A":"resetb_l","X":"rst_buf_n","VPWR":"vccd1","VPB":"vccd1",
                        "VGND":"vssd1","VNB":"vssd1"}
            need(buffer and named(buffer[1])==reset_pins,"Reset driver or power pins")
        else:
            need(f".{pin}({signal})" in wrapper,"Missing wrapper signal "+signal)
    rails = {p:v for p,v in user_conn.items() if p.startswith("v")}
    need(len(rails)==14 and all(pad_conn[k]==v for k,v in rails.items()), "wrapper supply path mismatch")
    pg = []
    gpios = []
    nonpg = []
    for cell, inst, ports in frame:
        if cell.startswith("sky130_ef_io__v"):
            pads = {k:v for k,v in ports.items() if k.endswith("_PAD")}
            need(len(pads)==1, "No package pad for "+inst)
            pin,signal = next(iter(pads.items()))
            pad = pad_conn[signal]
            pg.append(dict(package_pin=pad, instance=inst, macro=cell, cell_pad_pin=pin,
                           chip_io_net=signal, connections=ports))
        elif cell=="sky130_ef_io__gpiov2_pad":
            n=int(re.fullmatch(r"gpio\[(\d+)\]",ports["PAD"])[1])
            for pin, net in (("IN","gpio_in"),("IN_H","gpio_in_h"),("OUT","gpio_out"),
                    ("INP_DIS","gpio_inp_dis"), ("OE_N","gpio_oeb"), ("ENABLE_VDDIO","gpio_loopback_one")):
                need(ports[pin]==f"{net}[{n}]", f"frame GPIO {n} {pin} mapping")
            need(ports["DM"].replace(" ","") == "{"+",".join(f"gpio_dm{i}[{n}]" for i in (2,1,0))+"}",
                 f"frame GPIO {n} drive mode")
            mode = modes[n]
            dm, inp_dis, oeb = {0:("000",1,1),1:("001",0,1),3:("111",0,0),4:("110",1,0)}[mode]
            gpios.append(dict(gpio=n,cell_instance=inst,mode=mode,DM=dm,INP_DIS=inp_dis,OE_N=oeb,
                              macro_port=cf[n]["io_in"] or cf[n]["io_out"] or "unused",
                              VDDA=ports["VDDA"], VSSA=ports["VSSA"], VCCD=ports["VCCD"],
                              VSSD=ports["VSSD"], VDDIO=ports["VDDIO"], VSSIO=ports["VSSIO"]))
        elif cell in ("simple_por","xres_buf","sky130_fd_io__top_xres4v2"):
            nonpg.append(dict(instance=inst,macro=cell,connections=ports))
    gpios.sort(key=lambda x:x["gpio"])
    need([g["gpio"] for g in gpios]==list(range(44)), "duplicate or missing GPIO")
    need(len(pg)==18 and len({p["package_pin"] for p in pg})==18,"power pad count")
    stage = dict(caravel_lite="82785967af97887e5f62c19cee1e957462dfe7e6",
                 sky130A="3e0e31dcce8519a7dbb82590346db16d91b7244f", top="caravel_openframe",
                 harness_defines=["USE_POWER_PINS","FUNCTIONAL","UNIT_DELAY="],
                 model_sha256={p.relative_to(HERE).as_posix():hashlib.sha256(p.read_bytes()).hexdigest()
                               for p in sorted((HERE/"models").rglob("*.v"))},
                 chip_io_cell_counts=dict(counts), wrapper_supplies=rails,
                 reset_buffer=dict(type="sky130_fd_sc_hd__buf_16",instance="u_resetbuf",ports=reset_pins),
                 package_supply_pads=pg, reset_and_por=nonpg)
    if args.wrapper:
        check_wrapper(args.wrapper,gpios)
    if args.emit:
        RECORDS.write_text(json.dumps(stage,indent=2)+"\n",encoding="utf8")
        with (HERE/"gpio_modes.csv").open("w",encoding="utf8",newline="") as f:
            writer = csv.DictWriter(f,fieldnames=list(gpios[0]))
            writer.writeheader()
            writer.writerows(gpios)
    else:
        need(json.loads(RECORDS.read_text(encoding="utf8"))==stage,"Locked frame models or metadata changed")
        with (HERE/"gpio_modes.csv").open(encoding="utf8",newline="") as f:
            need(list(csv.DictReader(f))==[{k:str(v) for k,v in pad.items()} for pad in gpios],"GPIO table changed")
    print("FRAME_INVENTORY_PASS gpio=44 power_pads=18 wrapper_rails=14 constants=45 reset_pad=1")


if __name__=="__main__":
    inspect()
