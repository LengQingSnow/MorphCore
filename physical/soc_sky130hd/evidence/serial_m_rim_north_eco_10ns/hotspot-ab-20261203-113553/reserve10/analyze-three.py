"""Compare the three hotspot reservations using the original measurement definitions."""
from contextlib import redirect_stdout
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
import runpy

here = Path(__file__).resolve().parent
root = here.parent
# The original two-case analysis is also an executable report. Replay it and retain
# its verified baseline data and parsing functions for an identical 10% measurement.
with redirect_stdout(StringIO()):
    reference = runpy.run_path(str(root / "analyze.py"))
archived = json.loads((root / "summary.json").read_text(encoding="utf-8"))
for case in ("control", "reserve20"):
    assert archived[case] == reference["summary"][case], f"Archive mismatch: {case}"

def input_map(folder):
    return {line.split(maxsplit=1)[1]:line.split()[0]
            for line in (folder / "inputs.sha256").read_text().splitlines()}

old_inputs = input_map(root / "control")
new_inputs = input_map(here)
route_script = "/morphcore/physical/soc_sky130hd/hotspot-guides.tcl"
assert old_inputs.keys() == new_inputs.keys()
assert [p for p in old_inputs if old_inputs[p] != new_inputs[p]] == [route_script]
original = (root.parents[2] / "hotspot-guides.tcl").read_bytes()
trial = (here / "hotspot-guides.tcl").read_bytes()
assert sha256(original).hexdigest() == old_inputs[route_script]
assert sha256(trial).hexdigest() == new_inputs[route_script]
a = original.decode().splitlines()
b = trial.decode().splitlines()
assert len(a) == len(b)
edits = [(x,y) for x,y in zip(a,b) if x != y]
assert edits == [('if {$fraction ni {0.0 0.20}} {error "Select 0.0 (control) or 0.20 (candidate)"}',
                  'if {$fraction ne "0.10"} {error "Expected the 10% experiment"}')]
assert "HOTSPOT_GUIDE_TRIAL_FINISHED 0.10" in (here / "route.log").read_text()
case10 = reference["read_flow"](here)
nets, vias = reference["read_segments"](here / "segments.txt")
assert set(nets) == set(reference["lengths"][0])
case10["segment_file_nets"] = len(nets)
case10["hotspot_layer_change_sites"] = vias
layers = reference["layers"]
case10["hotspot_segment_length_um"] = {
    layer:sum(lengths[layer] for lengths in nets.values()) / reference["dbu_per_um"]
    for layer in layers}
case10["hotspot_nets_with_positive_length"] = {
    layer:sum(lengths[layer] > 0 for lengths in nets.values()) for layer in layers}
results = {"0%":archived["control"], "10%":case10, "20%":archived["reserve20"]}
for metrics in results.values():
    assert metrics["frozen_instances"] == 90037 and metrics["routed_nets"] == 69188
    assert metrics["hotspot_grid"]["met5"]["samples"] == 841
    lengths = metrics["hotspot_segment_length_um"]
    metrics["low_length_um"] = round(lengths["met1"] + lengths["met2"],2)
    metrics["upper_length_um"] = round(sum(lengths[k] for k in layers[2:]),2)
print(json.dumps(results, indent=2, ensure_ascii=False))
