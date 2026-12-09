"""Run one detailed-routing trial and enforce its evidence and resource gates."""
import json
import queue
import re
import subprocess
import sys
import threading
import time
from datetime import datetime, timezone
from pathlib import Path

out = Path("/out")
old_counts = {0: 162672, 1: 113841, 5: 30985}
clock = time.monotonic

def memory():
    with open("/proc/meminfo") as stats:
        vals = dict((key.rstrip(":"), int(value)) for key,value,*_ in map(str.split, stats)
                    if key in {"MemAvailable:", "SwapFree:"})
    cgroup = Path("/sys/fs/cgroup")
    vals["trial_rss_accounted_bytes"] = int((cgroup / "memory.current").read_text())
    vals["trial_swap_bytes"] = int((cgroup / "memory.swap.current").read_text())
    return vals

def save(name, obj):
    tmp = out / (name + ".tmp")
    tmp.write_text(json.dumps(obj, indent=2) + "\n")
    tmp.replace(out / name)

def receive(stream, mailbox):
    for line in stream:
        mailbox.put(line)
    mailbox.put(None)

def stop(proc):
    proc.terminate()
    try:
        proc.wait(timeout=15)
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait()

args = ["stdbuf", "-oL", "-eL", "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad",
        "-no_init", "-threads", "3", "-exit", sys.argv[1]]
started = clock()
child = subprocess.Popen(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         encoding="utf-8", errors="replace")
events = queue.Queue()
threading.Thread(target=receive, args=(child.stdout, events), daemon=True).start()
rounds = {}
current = None
reason = "openroad_exit"
decision = None
last_sample = started - 15
pressure_since = None
save("status.json", {"state":"running", "start_utc":datetime.now(timezone.utc).isoformat(), "pid":child.pid})
try:
    with (out/"route.log").open("w", buffering=1) as log, (out/"memory.jsonl").open("w", buffering=1) as mem:
        while True:
            now = clock()
            if now - last_sample >= 10:
                sample = memory()
                mem.write(json.dumps({"elapsed_s":round(now-started,1), **sample})+"\n")
                last_sample = now
                if sample["MemAvailable"] + sample["SwapFree"] < 768*1024:
                    if pressure_since is None:
                        pressure_since = now
                    elif now - pressure_since >= 15:
                        reason = "low_host_memory_and_swap"
                        break
                else:
                    pressure_since = None
            if now - started >= 3*3600:
                reason = "three_hour_trial_limit"
                break
            try:
                line = events.get(timeout=2)
            except queue.Empty:
                continue
            if line is None:
                break
            log.write(line)
            banner = re.search(r"Start (\d+)(?:st|nd|rd|th) optimization iteration", line)
            if banner:
                current = int(banner[1])
                rounds[current] = {"start_s":round(clock()-started,1)}
                if current > 5:
                    reason = "iteration_limit"
                    break
            count = re.search(r"DRT-0199.*Number of violations\s*=\s*(\d+)",line)
            if count and current is not None:
                rounds[current]["violations"] = int(count[1])
            timing = re.search(r"DRT-0267.*elapsed time = (\d+:\d\d:\d\d).*peak = ([\d.]+)",line)
            if timing and current is not None and "violations" in rounds[current] and "wall" not in rounds[current]:
                record = rounds[current]
                record.update(wall=timing[1], peak_mb=float(timing[2]), observed_s=round(clock()-started,1))
                if current in old_counts:
                    record["baseline_violations"] = old_counts[current]
                save("iterations.json",rounds)
                if current == 1:
                    improved = record["violations"] < old_counts[1]
                    decision = {"continue_to_round_5":improved,"iteration_1":record,
                                "iteration_0":rounds.get(0), "rule":"Round 1 must beat 113841 violations"}
                    save("round1-decision.json",decision)
                    if not improved:
                        reason = "round_1_did_not_improve"
                        break
        if reason != "openroad_exit" and child.poll() is None:
            stop(child)
        while True:
            try:
                line = events.get_nowait()
            except queue.Empty:
                break
            if line is not None:
                log.write(line)
    rc = child.wait()
except BaseException:
    if child.poll() is None:
        stop(child)
    raise
save("status.json", {"state":"stopped" if reason!="openroad_exit" else "exited",
     "reason":reason,"elapsed_s":round(clock()-started,1),"openroad_exit_code":rc,
     "decision":decision, "iterations":rounds})
sys.exit(rc if reason=="openroad_exit" else 0)
