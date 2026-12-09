from pathlib import Path
import sys,re,hashlib
folder=Path(sys.argv[1])
a,b=(folder/("sta-"+v) for v in ("before","upper"))
assert (folder/"sta-inputs-before.sha256").read_bytes()==(folder/"sta-inputs-upper.sha256").read_bytes()
for d in a,b:
    log=d.with_suffix(".log").read_text()
    assert f"ROUTE_ECO_STA_COMPLETE {d.name[4:]}" in log and "CLOCK_PERIOD 10.000000" in log
    assert re.search(r"Extract 69188 nets",log)
    assert d.joinpath("design.spef").stat().st_size>100_000_000
    assert not d.joinpath("constraints.rpt").read_text().strip()
    assert not re.search(r"^\[ERROR",log,re.M)
for kind in ("slew","cap"):
    def pins(d):
        return {s.split()[0] for s in d.joinpath(f"violators-{kind}.rpt").read_text().splitlines() if "(VIOLATED)" in s}
    old,new=pins(a),pins(b)
    print(f"Violating {kind} pins {len(old)} -> {len(new)}; added {len(new-old)}; cleared {len(old-new)}")
    assert old==new
    assert all("(VIOLATED)" not in d.joinpath(f"target-{kind}.rpt").read_text() for d in (a,b))
for kind in ("setup","hold"):
    def report(d):
        first=d.joinpath(f"target-{kind}.rpt").read_text().split("\nStartpoint:",1)[0]
        return (
            tuple(re.findall(r"^(?:Startpoint|Endpoint|Path Group|Path Type):.*$",first,re.M)),
            float(re.search(r"^\s*([-.\d]+) +slack \(MET\)",first,re.M)[1]),
        )
    old,new=report(a),report(b)
    assert old[0]==new[0]
    print(f"Worst {kind} through net14100 {old[1]:.7f} -> {new[1]:.7f} ns")
for d in (a,b):
    print(d.name)
    log=d.with_suffix(".log").read_text()
    for s in re.findall(r"^(?:worst slack|tns|Found ).*$",log,re.M):
        print(s)
    print("Worst minimum-path check:",
          next(s.strip() for s in d.joinpath("worst-hold.rpt").read_text().splitlines() if "library removal time" in s))
print("COMPARISON_COMPLETE")
