"""Keep reading the existing OpenROAD output after the original monitor is suspended."""
import json
import os
import re
import selectors
import shutil
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

out = Path("/out")
status = json.loads((out / "status.json").read_text())
pid = status["pid"]
proc = Path(f"/proc/{pid}")
stdout = proc / "fd/1"
state = "waiting_for_original_monitor"
assert "openroad" in (proc / "comm").read_text().lower()
assert os.readlink(stdout).startswith("pipe:")
start = time.monotonic()
done = None
count = None
round_number = None

def write_status(new_state):
    temp = out / "resume-status.tmp"
    temp.write_text(json.dumps({
        "state": new_state, "pid": pid, "latest_round": round_number,
        "latest_round_end_drvs": count, "final_drvs": done,
        "checked_utc": datetime.now(timezone.utc).isoformat()
    }, indent=2) + "\n")
    temp.replace(out / "resume-status.json")

fd = os.open(stdout, os.O_RDONLY | os.O_NONBLOCK)
write_status(state)
while not (out / "resume-monitor.go").exists():
    if time.monotonic() - start > 90:
        write_status("handoff_timed_out")
        sys.exit(2)
    time.sleep(0.1)
original_state = re.search(r"^State:\s+(\S)", Path("/proc/1/status").read_text(), re.M)[1]
assert original_state in {"T", "t"}, original_state
source_log = out / "route.log"
resumed_log = out / "route-resumed.log"
with resumed_log.open("xb") as log:
    with source_log.open("rb") as src:
        shutil.copyfileobj(src, log)
    for n in re.findall(rb"Start (\d+)(?:st|nd|rd|th) optimization iteration", source_log.read_bytes()):
        round_number = int(n)
    log.flush()
    selector = selectors.DefaultSelector()
    selector.register(fd, selectors.EVENT_READ)
    write_status("running")
    outstanding = b""
    while True:
        ready = selector.select(10)
        if not ready:
            write_status("running")
            continue
        data = os.read(fd, 65536)
        if not data:
            break
        log.write(data)
        log.flush()
        parts = (outstanding + data).split(b"\n")
        outstanding = parts.pop()
        for line in parts:
            banner = re.search(rb"Start (\d+)(?:st|nd|rd|th) optimization iteration", line)
            if banner:
                round_number = int(banner[1])
                count = None
            result = re.search(rb"DRT-0199.*Number of violations\s*=\s*(\d+)", line)
            if result:
                count = int(result[1])
            final = re.match(rb"ROUTE_FINAL_DRVS (\d+)", line)
            if final:
                done = int(final[1])
        write_status("running")
os.close(fd)
if done is not None and b"TRIAL_DATABASE_WRITTEN" in resumed_log.read_bytes() and (out / "trial-detail.odb").stat().st_size:
    write_status("complete")
else:
    write_status("router_exited_without_database_confirmation")
