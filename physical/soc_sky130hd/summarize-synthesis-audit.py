"""Tie a stored cell-mapping proof to the byte-identical replay of the production RTL."""
import hashlib
import json
from pathlib import Path
import sys

def sha(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()

def record(path):
    return json.loads(path.read_text())

def require(condition, reason):
    if not condition:
        raise ValueError(reason)

replay, cone, physical = (Path(arg).resolve(strict=True) for arg in sys.argv[1:4])
status = (replay / "replay.status").read_text().splitlines()
require("PHYSICAL_REPLAY_BYTE_IDENTICAL" in status and "GENERIC_ABC_PROVEN" in status, "Incomplete replay")
require("Networks are equivalent" in (replay / "generic-abc-cec.log").read_text(), "Missing generic proof")
summary = record(cone / "result.json")
sampled = record(cone / "sampled-data-result.json")
require(sampled["equivalent"] and sampled["counterexample_outputs"] == [], "Mapped CEC failed")
require("Networks are equivalent" in (cone / "sampled-data-abc.log").read_text(), "Missing mapped proof")
for side, key in (("gold", "reference"), ("gate", "mapped")):
    require(sha(replay / (key + ".v")) == summary[side + "_sha256"], key + " input mismatch")
    require(sha(cone / (side + ".json.gz")) == sampled[side + "_json_gz_sha256"], side + " evidence mismatch")
for key in ("input_bits", "output_bits", "aig_cells"):
    require(summary[key] == sampled[key], key + " boundary mismatch")
require(sampled["enable_gated_d_pins"] == summary["storage_masters"]["sky130_fd_sc_hd__edfxtp_1"], "Enable count mismatch")
pairs = [line.split() for line in (replay / "replay.sha256").read_text().splitlines()]
require(len(pairs)==4 and pairs[2][0]==pairs[3][0]==sha(physical), "The physical design uses a different netlist")
rtl_hash, rtl_path = (replay / "inputs.sha256").read_text().splitlines()[0].split(None,1)
require(sha(Path(rtl_path.strip())) == rtl_hash, "Frozen RTL has changed")
evidence={
    "stage":"production RTL replay, generic ABC combinational map, technology-mapped sampled next-state cones",
    "source_rtl_sha256":rtl_hash, "physical_synthesis_sha256":sha(physical),
    "generic_reference_sha256":summary["gold_sha256"],"technology_mapped_sha256":summary["gate_sha256"],
    "generic_abc_equivalent":True, "technology_mapping_equivalent":True,
    "matched_storage":summary["storage_masters"], "boolean_inputs":sampled["input_bits"],
    "boolean_outputs":sampled["output_bits"],"enable_gated_d_pins":sampled["enable_gated_d_pins"],
    "scope":"The generic reference uses Yosys RTL elaboration, state encoding and sequential mapping. The comparison observes all other real storage inputs and masks D only when the verified edfxtp_1 enable is low.",
    "inputs":{"replay":str(replay),"boolean_proof":str(cone),"physical_netlist":str(physical)}
}
out=replay/"synthesis-proof-chain.json"
out.write_text(json.dumps(evidence,indent=2)+"\n")
print(out)
