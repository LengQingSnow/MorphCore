"""Continue the recovered design using the archived single-step DRT driver."""

import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess

OUT = Path("/out")
INPUT = Path("/checkpoint/snapshots/drt_iter14.odb")
OPENROAD = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
DRIVER = "/drivers/e1-overnight-repair.tcl"
LIMIT = 120


def publish(name, text):
    target = OUT / name
    tmp = target.with_name(target.name + ".tmp")
    tmp.write_text(text, encoding="utf-8")
    tmp.replace(target)


def digest(path):
    checksum = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            checksum.update(block)
    return checksum.hexdigest()


def save(board, number, markers):
    latest = OUT / "latest.odb"
    if latest.exists():
        previous = OUT / "previous.tmp.odb"
        shutil.copyfile(latest, previous)
        previous.replace(OUT / "previous.odb")
    checksum = digest(board)
    board.replace(latest)
    publish("latest.sha256", f"{checksum}  latest.odb\n")
    publish("checkpoint.json", json.dumps(
        {"round": number, "drc": markers, "sha256": checksum}, indent=2
    ) + "\n")
    return latest


def hold(reason, completed, markers):
    publish("stage.txt", "hold\n")
    state = {"reason": reason, "completed_round": completed, "drc": markers}
    publish("hold-ready.json", json.dumps(state, indent=2) + "\n")
    print(json.dumps(state), flush=True)
    while True:
        signal.pause()


expected = json.loads(Path("/checkpoint/checkpoint.json").read_text())
if expected["round"] != 14 or digest(INPUT) != expected["sha256"]:
    hold("round_14_input_checksum_mismatch", 14, 194)
board = INPUT
markers = 194
for number in range(15, LIMIT + 1):
    log = OUT / f"round-{number}.log"
    env = dict(os.environ, MORPH_RESUME_BOARD=str(board), MORPH_RESUME_ACTION="run",
               MORPH_RESUME_NEXT=str(number), E1_OVERNIGHT_SDC="/checkpoint/clock.sdc")
    publish("stage.txt", f"running round {number}\n")
    with log.open("x") as output:
        rc = subprocess.run(
            [OPENROAD, "-no_init", "-threads", "2", "-exit", DRIVER],
            stdout=output, stderr=subprocess.STDOUT, env=env,
        ).returncode
    text = log.read_text(errors="replace")
    result = re.search(fr"^RESUME_ROUND_SAVED {number} (\d+)$", text, re.MULTILINE)
    candidate = OUT / f"round-{number}.odb"
    if rc or not result or not candidate.is_file() or candidate.stat().st_size == 0:
        hold(f"round_{number}_failed_exit_{rc}", number - 1, markers)
    markers = int(result[1])
    board = save(candidate, number, markers)
    with (OUT / "rounds.tsv").open("a", encoding="utf-8") as history:
        history.write(f"{number}\t{markers}\n")
    print(f"RESUMED_ROUND_SAVED {number} {markers}", flush=True)
    if markers == 0:
        hold("router_reported_DRC_zero", number, markers)
hold("cumulative_round_limit", LIMIT, markers)
