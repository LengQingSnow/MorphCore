import json
import math
import os
from pathlib import Path
import re
import signal
import subprocess


out = Path("/out")
binary = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
fatal_pattern = re.compile(r"\[ERROR(?:\s|\])|FATAL|Signal \d+ received|Segmentation fault|^DRT-1010$", re.I)
start_pattern = re.compile(r"\bStart (\d+)(?:st|nd|rd|th) .* iteration\.")
drc_pattern = re.compile(r"\[INFO DRT-0199\].*Number of violations = (\d+)")
status = {"iterations": [], "stop_reason": None, "fatal": None}
prev_count = 93
max_iterations = 3
with (out / "native-routing.log").open("w", buffering=1) as log:
    cmd = ["stdbuf", "-oL", "-eL", binary, "-no_init", "-threads", "3", "-exit", "/drivers/continue-native.tcl"]
    with subprocess.Popen(cmd, start_new_session=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          encoding="utf-8", errors="replace") as child:
        for line in child.stdout:
            log.write(line)
            if m := start_pattern.search(line):
                status["iterations"].append({"local_iteration": int(m.group(1))})
                if len(status["iterations"]) > max_iterations:
                    status["stop_reason"] = "iteration_limit"
            if m := drc_pattern.search(line):
                drc = int(m.group(1))
                item = status["iterations"][-1]
                item["drc"] = drc
                threshold = min(prev_count + max(10, math.ceil(prev_count * 0.20)), 117)
                item["worsening_threshold"] = threshold
                if drc >= threshold:
                    status["stop_reason"] = "drc_worsened"
                prev_count = drc
            if fatal_pattern.search(line) and status["fatal"] is None:
                status["fatal"] = line.strip()
                status["stop_reason"] = "fatal"
            if status["stop_reason"] is not None and child.poll() is None:
                try:
                    os.killpg(child.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
        status["exit_code"] = child.wait()

final = out / "native-final.odb"
status["final_db"] = final.is_file()
status["drc_1010"] = "DRT-1010" in (out / "native-routing.log").read_text(errors="replace")
if not status["stop_reason"]:
    if status["exit_code"] or not status["iterations"]:
        status["stop_reason"] = "tool_exit"
    else:
        status["stop_reason"] = "drc_zero" if status["iterations"][-1].get("drc") == 0 else "budget_or_native_exit"
(out / "native-routing-status.json").write_text(json.dumps(status, indent=2) + "\n")
print(json.dumps(status), flush=True)

for number, iteration in enumerate(status["iterations"], start=3):
    if "drc" not in iteration:
        break
    local = iteration["local_iteration"]
    drc = iteration["drc"]
    snapshot = out / "native-snapshots" / f"drt_iter{local}.odb"
    if not snapshot.is_file():
        if not (drc == 0 and final.is_file()):
            continue
        snapshot = final
    report = out / f"native-drc.rpt-{local}.rpt"
    if not report.is_file() and drc == 0:
        report = out / "native-drc.rpt"
    subprocess.run(["python3", "-B", "/drivers/continue-audit.py", str(number), str(snapshot), str(drc), str(report)],
                   check=True)
