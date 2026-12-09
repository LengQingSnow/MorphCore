"""Use actual Yosys bit IDs to choose optional register-state matches for EQY."""
import collections
import gzip
import json
from pathlib import Path
import re
import sys

def load_side(path):
    with gzip.open(path, "rt") as src:
        top = json.load(src)["modules"]["morphcore_soc"]
    storage = {cell["connections"]["Q"][0] for cell in top["cells"].values()
               if "DFF" in cell["type"] or "LATCH" in cell["type"]}
    names = {name: wire["bits"][0] for name, wire in top["netnames"].items()
             if not wire["hide_name"] and len(wire["bits"]) == 1 and wire["bits"][0] in storage}
    ports = {k: (v["direction"], len(v["bits"])) for k, v in top["ports"].items()}
    return storage, names, ports

def family(name):
    return re.sub(r"\[\d+\]$", "", name)

def expr(names):
    return "/^(?:" + "|".join(re.escape(n).replace("/", r"\/") for n in names) + ")$/"

def main(folder, out):
    gs, gn, gp = load_side(folder / "gold.json.gz")
    ts, tn, tp = load_side(folder / "gate.json.gz")
    assert gp == tp and len(gp) == 110, "Top/SRAM boundary mismatch"
    aliases = collections.defaultdict(set)
    targets = collections.defaultdict(set)
    sources = collections.defaultdict(set)
    def encoding(name):
        tail = name.rsplit(".", 1)[-1]
        return bool(re.search("state|fsm|_cs($|\\[)", tail, re.I))
    encoded_g = {bit for name,bit in gn.items() if encoding(name)}
    encoded_t = {bit for name,bit in tn.items() if encoding(name)}
    for name in gn.keys() & tn.keys():
        g, t = gn[name], tn[name]
        targets[g].add(t)
        sources[t].add(g)
        aliases[g,t].add(name)
    names_by_family = collections.defaultdict(list)
    for (g,t), alias in sorted(aliases.items()):
        if len(targets[g]) != 1 or len(sources[t]) != 1 or g in encoded_g or t in encoded_t:
            continue
        name = min(alias, key=lambda n: (not re.search(r"_q(?:\[|$)|_reg(?:\[|$)", n),len(n),n))
        if name not in gp:
            names_by_family[family(name)].append(name)
    # Each output remains an obligation. Matching one FF never discharges its next-state logic.
    sets = [sorted(names) for _,names in sorted(names_by_family.items())]
    names = sorted({n for group in sets for n in group} | set(gp))
    with (out / "proof.eqy").open("w") as f:
        print("[options]\ninsbuf off\n[gold]\nread_rtlil /inputs/gold.il\n[gate]\nread_rtlil /inputs/gate.il\n[script]\nhierarchy -check -top morphcore_soc\nclk2fflogic\nopt_clean\n[match morphcore_soc]\nnodefault",file=f)
        for i in range(0, len(names), 100):
            print("gold-match", expr(names[i:i+100]), file=f)
        print("[collect morphcore_soc]\nsolo *", file=f)
        for group in sets:
            for i in range(0,len(group),64):
                print("group", expr(group[i:i+64]), file=f)
        for name in sorted(gp):
            print("join", expr([name]), file=f)
        print("[strategy sat]\nuse sat\ndepth 4\ntimeout 45",file=f)
    print("storage outputs gold/gate",len(gs),len(ts),"individually named state matches",len(names)-len(gp),"required external ports",len(gp))

if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
