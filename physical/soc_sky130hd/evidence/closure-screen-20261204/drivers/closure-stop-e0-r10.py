from pathlib import Path
import hashlib
import os
import re
import signal
import time

folder = Path("/trial/E0")
route = folder/"detail.log"
checkpoint = folder/"snapshots/drt_iter10.odb"
markers = folder/"route_drc.rpt-10.rpt"
deadline = time.monotonic() + 2*3600
while time.monotonic() < deadline:
    if checkpoint.is_file() and checkpoint.stat().st_size > 100_000_000 \
        and markers.is_file() and markers.stat().st_size > 0 \
        and re.search(r"Start 11th optimization iteration", route.read_text(errors="replace")):
        pids = []
        for proc in Path("/proc").iterdir():
            if not proc.name.isdigit():
                continue
            try:
                cmd = (proc/"cmdline").read_bytes().split(b"\0")
                env = (proc/"environ").read_bytes().split(b"\0")
            except OSError:
                continue
            if cmd[0].endswith(b"/openroad") and b"/driver/closure-screen-route.tcl" in cmd \
                and b"CLOSURE_BRANCH=/trial/E0" in env and not any(e.startswith(b"CLOSURE_STA_DB=") for e in env):
                pids.append(int(proc.name))
        if len(pids) != 1:
            raise SystemExit(f"Expected exactly one E0 router, found {pids}")
        receipt = folder/"screen-stop-receipt.txt"
        contents = f"checkpoint={checkpoint.name}\nsha256={hashlib.sha256(checkpoint.read_bytes()).hexdigest()}\nrouter_pid={pids[0]}\n"
        receipt.write_text(contents)
        os.kill(pids[0], signal.SIGTERM)
        break
    time.sleep(3)
else:
    raise SystemExit("E0 round-10 checkpoint did not arrive within two hours")
