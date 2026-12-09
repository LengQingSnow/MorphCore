import json
import os
from pathlib import Path
import subprocess


out = Path("/out")
binary = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
results = []
for round_no in range(2, 6):
    check = out / "checks" / f"round-{round_no}.json"
    if not check.is_file():
        continue
    data = json.loads(check.read_text())
    if data["connectivity"] != 1:
        continue
    snapshot = data["snapshot"]
    final = round_no >= 3 and data["router_drc"] == 0
    if final:
        candidate = out / "native-final.odb"
        route_log = (out / "native-routing.log").read_text(errors="replace")
        if not candidate.is_file() or "NATIVE_FINAL drc=0 connectivity=1" not in route_log:
            results.append({"round": round_no, "reason": "zero_snapshot_not_finalized"})
            continue
        snapshot = str(candidate)
    log_path = out / "timing" / f"round-{round_no}.log"
    env = dict(os.environ, TIMING_ODB=snapshot, FULL_STA=str(int(final)))
    with log_path.open("w") as log:
        completed = subprocess.run([binary, "-no_init", "-threads", "2", "-exit", "/drivers/continue-clock-sta.tcl"],
                                   env=env, stdout=log, stderr=subprocess.STDOUT)
    row = {"round": round_no, "odb": snapshot, "full_sta": final, "exit_code": completed.returncode,
           "sta_done": "CLOCK_STA_DONE" in log_path.read_text(errors="replace")}
    results.append(row)
    print(json.dumps(row), flush=True)
(out / "timing" / "rerun-status.json").write_text(json.dumps(results, indent=2) + "\n")
