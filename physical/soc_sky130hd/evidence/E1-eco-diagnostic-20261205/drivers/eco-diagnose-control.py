from pathlib import Path
import json
import re
import subprocess
import sys
import threading

root = Path("/out")
log = root/"control.log"
binary = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
fatal = re.compile(r"\[ERROR(?:\s|\])|FATAL|Signal \d+ received|Segmentation fault|^DRT-1010$", re.I)
hit = None
with log.open("w",buffering=1) as out:
    cmd = ["stdbuf","-oL","-eL",binary,"-no_init","-threads","3","-exit","/drivers/eco-diagnose-control.tcl"]
    with subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,encoding="utf-8",errors="replace") as child:
        timedout = threading.Event()
        def limit():
            timedout.set()
            if child.poll() is None:
                child.kill()
        timer = threading.Timer(900, limit)
        timer.start()
        try:
            for line in child.stdout:
                out.write(line)
                if hit is None and fatal.search(line):
                    hit = line.strip()
                    if child.poll() is None:
                        child.kill()
            rc = child.wait()
        finally:
            timer.cancel()

state = {"exit_code":rc,"fatal":hit,"timeout":timedout.is_set()}
text = log.read_text(errors="replace")
state["step_started"] = len(re.findall(r"\bStart \d+(?:st|nd|rd|th) .* iteration\.",text))
state["step_finished"] = "CONTROL_STEP_RETURNED" in text
state["result_odb"] = "control.odb" if (root/"control.odb").is_file() else None
state["verdict"] = "fatal_stop" if hit else "time_limit_stop" if timedout.is_set() else "verified_step" if rc == 0 and state["step_finished"] and state["result_odb"] else "stopped_without_result"
temp = root/"control-status.tmp"
temp.write_text(json.dumps(state,indent=2)+"\n")
temp.replace(root/"control-status.json")
print(json.dumps(state),flush=True)
sys.exit(0 if state["verdict"] == "verified_step" else 1)
