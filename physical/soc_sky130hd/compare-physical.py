"""Write reproducible ORFS-Agent ranking and worst-path comparisons from ORFS outputs."""
import json
import sys
import tempfile
from pathlib import Path

p = Path(__file__).resolve().parent
sys.path.insert(0, str(p.parents[1] / "agents" / "orfs_agent"))
from optimize import OptimizationWorkflow

workflow = OptimizationWorkflow("sky130hd", "ibex", "ECP")
root = p / "artifacts/logs/sky130hd/morphcore_soc"
stages = [
    ("2_1_floorplan.json", "floorplan"),
    ("3_5_place_dp.json", "detailedplace"),
    ("4_1_cts.json", "cts"),
    ("5_1_grt.json", "globalroute"),
    ("5_2_route.json", "detailedroute"),
    ("6_report.json", "finish"),
]
data = {}
runs = []
with tempfile.TemporaryDirectory() as directory:
    dump = Path(directory)
    (dump / "logs_dump").mkdir()
    for i, d in enumerate(sorted(root.iterdir()), start=1):
        row = {}
        for filename, stage in stages:
            f = d / filename
            if not f.is_file():
                continue
            j = json.loads(f.read_text())
            row[stage] = {key.removeprefix(stage + "__"): val for key, val in j.items()
                          if key.startswith(stage + "__") and (key.endswith(("__ws", "__tns",
                          "__drc_errors", "__wirelength", "__power__total", "__area__stdcell")))}
        prof = p / "evidence" / d.name / "3_place-setup-paths.json"
        if prof.is_file():
            checks = json.loads(prof.read_text())["checks"]
            worst = min((c for c in checks if c["path_group"] == "core_clock"), key=lambda c: c["slack"])
            pins = worst["source_path"]
            delays = {"wires_ns": 0, "inverters_and_buffers_ns": 0, "other_gates_ns": 0}
            wires = []
            for a, b in zip(pins, pins[1:]):
                same = a["instance"] == b["instance"]
                if same:
                    kind = ("inverters_and_buffers_ns" if any(k in a["cell"] for k in ("__buf_", "__inv_"))
                            else "other_gates_ns")
                else:
                    kind = "wires_ns"
                    length = 1e6 * (abs(a["x"] - b["x"]) + abs(a["y"] - b["y"]))
                    wires.append((length, a["pin"], b["pin"]))
                delays[kind] += (b["arrival"] - a["arrival"]) * 1e9
            row["sampled_core_path"] = {
                "from": worst["startpoint"], "to": worst["endpoint"], "slack_ns": worst["slack"] * 1e9,
                "gate_arcs_excluding_launch_Q": len(pins) - 1 - len(wires),
                "launch_Q_arrival_ns": pins[0]["arrival"] * 1e9,
                **{k: round(v, 4) for k, v in delays.items()},
                "sum_pin_manhattan_um": round(sum(w[0] for w in wires), 1),
                "longest_net_hop": max(wires, default=None),
            }
        data[d.name] = row
        link = dump / "logs_dump" / f"base_{i}"
        link.symlink_to(d, target_is_directory=True)
        metrics = workflow._parse_run_metrics(dump, i, 10.0)
        if "cts_ws" in metrics or "worst_slack" in metrics:
            runs.append({"iteration": 1, "run": i, "parameters": {"variant": d.name},
                         "metrics": metrics})
agent = workflow.analyze_metrics({"runs": runs})
out = p / "evidence/variant-comparison.json"
out.write_text(json.dumps({"timing_unit": "ns", "variants": data, "orfs_agent_analysis": agent},
                          indent=2) + "\n", encoding="utf8")
print(f"{len(data)} measured variants, {len(runs)} eligible for ORFS-Agent ECP ranking.")
if agent["best_run"]:
    print(agent["best_run"])
