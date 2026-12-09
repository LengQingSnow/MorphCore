import json
import os
from pathlib import Path
import re
import subprocess
import sys


out = Path("/out")
binary = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
inputs = [
    (0, "/baseline/round-53.odb", 0, "/baseline/router-drc.rpt"),
    (1, "/out/input/round-1.odb", 93, "/prior/control-drc.rpt"),
]
for round_no, path, count, report in inputs:
    checked = subprocess.run(
        ["python3", "-B", "/drivers/continue-audit.py", str(round_no), path, str(count), report],
        capture_output=True, text=True, check=True,
    )
    if checked.stdout.strip() != "continue":
        raise RuntimeError(f"Input audit for round {round_no} failed: {checked.stdout}")

fatal = re.compile(r"\[ERROR(?:\s|\])|FATAL|Signal \d+ received|Segmentation fault|^DRT-1010$", re.I)
step_start = re.compile(r"\bStart \d+(?:st|nd|rd|th) .* iteration\.")
round_start = re.compile(r"^ROUND_BEGIN (\d+)")
state = {"started_rounds": [], "router_iterations": 0, "fatal": None, "fatal_round": None}
current = None
with (out / "routing.log").open("w", buffering=1) as log:
    cmd = ["stdbuf", "-oL", "-eL", binary, "-no_init", "-threads", "3", "-exit", "/drivers/continue-control.tcl"]
    with subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          encoding="utf-8", errors="replace", start_new_session=True) as child:
        for line in child.stdout:
            log.write(line)
            if match := round_start.match(line):
                current = int(match.group(1))
                state["started_rounds"].append(current)
            if step_start.search(line):
                state["router_iterations"] += 1
            if state["fatal"] is None and fatal.search(line):
                state["fatal"] = line.strip()
                state["fatal_round"] = current
                if child.poll() is None:
                    try:
                        os.killpg(child.pid, 9)
                    except ProcessLookupError:
                        pass
        state["exit_code"] = child.wait()

state["audited_rounds"] = [r for r in range(2, 6) if (out / "checks" / f"round-{r}.json").is_file()]
state["final_db"] = (out / "session-final.odb").is_file()
state["drc_1010"] = "DRT-1010" in (out / "routing.log").read_text(errors="replace")
(out / "routing-status.json").write_text(json.dumps(state, indent=2) + "\n")
print(json.dumps(state), flush=True)
sys.exit(state["exit_code"])
