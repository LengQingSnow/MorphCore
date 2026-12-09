"""Run the merged candidate and keep the last complete checkpoint published."""

import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess

WORK = Path("/closure")
EXTENSION = Path("/out")
OPENROAD = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
RESUME = (
    "/morphcore/physical/soc_sky130hd/evidence/e1-overnight-rerun-20261204/"
    "drivers/e1-overnight-repair.tcl"
)
LIMIT = 120


def publish(name, content):
    destination = WORK / name
    temporary = destination.with_suffix(".tmp")
    temporary.write_text(content, encoding="utf-8")
    temporary.replace(destination)


def keep_checkpoint(board, number):
    assert board.is_file() and board.stat().st_size > 50_000_000, board
    temporary = WORK / "latest.tmp.odb"
    checksum = hashlib.sha256()
    with board.open("rb") as source, temporary.open("wb") as target:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            target.write(block)
            checksum.update(block)
        target.flush()
        os.fsync(target.fileno())
    temporary.replace(WORK / "latest.odb")
    publish("latest.sha256", f"{checksum.hexdigest()}  latest.odb\n")
    publish("checkpoint.json", json.dumps({"source": str(board), "round": number,
                                          "sha256": checksum.hexdigest()}, indent=2) + "\n")


def hold(reason, completed=None, markers=None):
    state = {"state": "hold", "reason": reason, "completed_round": completed, "drc": markers}
    publish("stage.txt", "hold\n")
    publish("hold-ready.json", json.dumps(state, indent=2) + "\n")
    print(json.dumps(state), flush=True)
    while True:
        signal.pause()


def snapshot_if_completed(log, last):
    iterations = [int(n) for n in re.findall(
        r"Start (\d+)(?:st|nd|rd|th) optimization iteration", log)]
    if not iterations:
        return last
    completed = iterations[-1] - 1
    for number in range(completed, last, -1):
        path = WORK / "snapshots" / f"drt_iter{number}.odb"
        if path.is_file() and path.stat().st_size > 50_000_000:
            keep_checkpoint(path, number)
            return number
    return last


publish("stage.txt", "preparing integrated candidate\n")
native_log = WORK / "detail.log"
last = -1
entered = False
with native_log.open("w") as output:
    child = subprocess.Popen(
        [OPENROAD, "-no_init", "-threads", "4", "-exit", "/drivers/prepare-route.tcl"],
        stdout=output, stderr=subprocess.STDOUT,
    )
    while child.poll() is None:
        text = native_log.read_text(errors="replace")
        if not entered and "CLOSURE_DRT_START" in text:
            keep_checkpoint(WORK / "detailed-input.odb", None)
            publish("stage.txt", "native detailed routing\n")
            entered = True
        last = snapshot_if_completed(text, last)
        try:
            child.wait(timeout=15)
        except subprocess.TimeoutExpired:
            pass

text = native_log.read_text(errors="replace")
if not entered and (WORK / "detailed-input.odb").is_file():
    keep_checkpoint(WORK / "detailed-input.odb", None)
last = snapshot_if_completed(text, last)
result = re.findall(r"^CLOSURE_NATIVE_RESULT (\d+) (\d+)$", text, re.MULTILINE)
rounds = re.findall(r"Start (\d+)(?:st|nd|rd|th) optimization iteration", text)
if child.returncode or not result:
    hold(f"preparation_or_native_failed_exit_{child.returncode}", None if last < 0 else last)
marker_count, connected = map(int, result[-1])
done = int(rounds[-1]) if rounds else 0
board = WORK / "native-final.odb"
keep_checkpoint(board, done)
if not connected:
    hold("native_connectivity_failed", done, marker_count)
if marker_count == 0:
    hold("router_reported_DRC_zero", done, marker_count)

publish("stage.txt", "checkpoint extension\n")
for round_number in range(done + 1, LIMIT + 1):
    extension_log = EXTENSION / f"round-{round_number}.log"
    env = dict(os.environ, MORPH_RESUME_BOARD=str(board), MORPH_RESUME_ACTION="run",
               MORPH_RESUME_NEXT=str(round_number), E1_OVERNIGHT_SDC=str(WORK / "clock.sdc"))
    with extension_log.open("w") as output:
        rc = subprocess.run([OPENROAD, "-no_init", "-threads", "4", "-exit", RESUME],
                            stdout=output, stderr=subprocess.STDOUT, env=env).returncode
    marker = re.search(fr"^RESUME_ROUND_SAVED {round_number} (\d+)$",
                       extension_log.read_text(errors="replace"), re.MULTILINE)
    candidate = EXTENSION / f"round-{round_number}.odb"
    if rc or not marker or not candidate.is_file():
        hold(f"extension_round_{round_number}_failed_exit_{rc}", round_number - 1, marker_count)
    board = candidate
    marker_count = int(marker[1])
    keep_checkpoint(board, round_number)
    with (EXTENSION / "rounds.txt").open("a", encoding="utf-8") as records:
        records.write(f"{round_number} {marker_count}\n")
    if marker_count == 0:
        hold("router_reported_DRC_zero", round_number, marker_count)
hold("cumulative_round_limit", LIMIT, marker_count)
