"""Start from the saved pre-DRT design and publish complete round checkpoints."""

import hashlib
import json
import os
from pathlib import Path
import re
import signal
import subprocess

WORK = Path("/closure")
OPENROAD = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
INPUT = Path(os.getenv("MORPHCORE_SEED_ODB", "/input/detailed-input.odb"))
EXPECTED = os.getenv("MORPHCORE_SEED_SHA", "06c09d1176e549808312eb15788734c5ca51adfe170530b7924958d10a9ee0d4")
START = int(os.getenv("MORPHCORE_START_ROUND", "0"))
SEED_ROUND = START - 1 if START else None
SEED_DRC = int(os.environ["MORPHCORE_SEED_DRC"]) if START else None


def publish(name, text):
    path = WORK / name
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(text, encoding="utf-8")
    tmp.replace(path)


def hold(reason, number, drc):
    state = {"state": "hold", "reason": reason, "completed_round": number, "drc": drc}
    publish("hold-ready.json", json.dumps(state, indent=2) + "\n")
    publish("stage.txt", "hold\n")
    print(json.dumps(state), flush=True)
    while True:
        signal.pause()


def checkpoint(board, number, drc):
    if not board.is_file() or board.stat().st_size < 50_000_000:
        raise RuntimeError(f"Missing or incomplete ODB: {board}")
    tmp = WORK / "latest.tmp.odb"
    checksum = hashlib.sha256()
    with board.open("rb") as source, tmp.open("wb") as destination:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            destination.write(chunk)
            checksum.update(chunk)
        destination.flush()
        os.fsync(destination.fileno())
    digest = checksum.hexdigest()
    tmp.replace(WORK / "latest.odb")
    publish("latest.sha256", f"{digest}  latest.odb\n")
    publish("checkpoint.json", json.dumps(
        {"source": str(board), "round": number, "drc": drc, "sha256": digest},
        indent=2,
    ) + "\n")
    print(f"CHECKPOINT_SAVED {number} {drc} {board}", flush=True)
    return digest


def native_progress(text):
    sections = re.split(r"Start (\d+)(?:st|nd|rd|th) optimization iteration", text)
    for i in range(1, len(sections) - 2, 2):
        number = int(sections[i])
        marker = re.search(r"\[INFO DRT-0199\]\s+Number of violations = (\d+)", sections[i + 1])
        if marker:
            yield START + number, int(marker[1]), WORK / "snapshots" / f"drt_iter{number}.odb"


def extension_progress(text):
    for number, count, idx in re.findall(r"^EXTENSION_SAVED (\d+) (\d+) (\d+)$", text, re.M):
        yield int(number), int(count), WORK / "extension" / "snapshots" / f"drt_iter{idx}.odb"


def run(log_name, status, progress, saved, extension_start=None):
    log = WORK / log_name
    env = os.environ.copy()
    if extension_start is not None:
        env["MORPHCORE_EXTENSION_START"] = str(extension_start)
    publish("stage.txt", status + "\n")
    with log.open("x") as output:
        child = subprocess.Popen(
            [OPENROAD, "-no_init", "-threads", "4", "-exit", "/drivers/reroute-merged.tcl"],
            stdout=output,
            stderr=subprocess.STDOUT,
            env=env,
        )
        while True:
            completed = child.poll()
            text = log.read_text(errors="replace")
            for number, count, board in progress(text):
                if number > saved[0]:
                    checkpoint(board, number, count)
                    saved = number, count
            if completed is not None:
                return completed, text, saved
            try:
                child.wait(timeout=10)
            except subprocess.TimeoutExpired:
                pass


publish("stage.txt", "verifying detailed-routing input\n")
if checkpoint(INPUT, SEED_ROUND, SEED_DRC) != EXPECTED:
    hold("input_checksum_mismatch", None, None)
code, text, saved = run("detail.log", "native detailed routing", native_progress,
                        (START - 1, SEED_DRC))
result = re.search(r"^CLOSURE_NATIVE_RESULT (\d+) (\d+)$", text, re.M)
if code or not result:
    hold(f"native_failed_exit_{code}", *saved)
count, connected = map(int, result.groups())
rounds = re.findall(r"Start (\d+)(?:st|nd|rd|th) optimization iteration", text)
number = START + (int(rounds[-1]) if rounds else 0)
checkpoint(WORK / "native-final.odb", number, count)
if not connected:
    hold("native_connectivity_failed", number, count)
if count == 0:
    hold("router_reported_DRC_zero", number, count)
code, text, saved = run("extension.log", "continuous extension", extension_progress,
                        (number, count), number + 1)
result = re.search(r"^EXTENSION_RESULT (\d+) (\d+) (\d+)$", text, re.M)
if code or not result:
    hold(f"extension_failed_exit_{code}", *saved)
number, count, connected = map(int, result.groups())
if not connected:
    hold("extension_connectivity_failed", *saved)
checkpoint(WORK / "final.odb", number, count)
hold("router_reported_DRC_zero" if count == 0 else "cumulative_round_limit", number, count)
