import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess

ROOT = Path("/overnight")
DRIVERS = ROOT/"drivers"
OR = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
LIMIT = 110


def publish(name, content):
    target = ROOT/name
    tmp = target.with_suffix(".tmp")
    tmp.write_text(content, encoding="utf-8")
    tmp.replace(target)


def run(script, log, extra=None):
    cmd = [OR,"-no_init","-threads","3","-exit",str(DRIVERS/script)]
    with log.open("w") as output:
        return subprocess.run(cmd, stdout=output, stderr=subprocess.STDOUT,
                              env=dict(os.environ, **(extra or {}))).returncode


def hold(reason, board=None, completed=None, markers=None):
    state = {"state":"ready_to_pause","reason":reason,"round":completed,"drc":markers}
    if board is not None and board.is_file():
        copy = ROOT/"last.tmp.odb"
        shutil.copyfile(board, copy)
        copy.replace(ROOT/"last.odb")
        shutil.copyfile(os.environ["E1_OVERNIGHT_SDC"], ROOT/"last.sdc")
        digest = hashlib.sha256()
        with (ROOT/"last.odb").open("rb") as f:
            for block in iter(lambda: f.read(1024*1024), b""):
                digest.update(block)
        sha = digest.hexdigest()
        publish("last.sha256",f"{sha}  last.odb\n")
        state.update(odb="last.odb", source=str(board.relative_to(ROOT)), sha256=sha)
    publish("stage.txt","hold\n")
    publish("hold-ready.json",json.dumps(state,indent=2)+"\n")
    print(json.dumps(state),flush=True)
    while True:
        signal.pause()


def latest_checkpoint(log):
    starts = [int(n) for n in re.findall(r"Start (\d+)(?:st|nd|rd|th) optimization iteration", log)]
    for n in reversed(starts[:-1]):
        path = ROOT/"native/snapshots"/f"drt_iter{n}.odb"
        if path.exists() and path.stat().st_size > 100_000_000:
            return path, n
    return None, None


native = ROOT/"native"
rc = run("e1-overnight-native.tcl",native/"detail.log")
log = (native/"detail.log").read_text(errors="replace")
final = native/"final.odb"
if rc != 0 or not final.is_file():
    point, number = latest_checkpoint(log)
    hold(f"native_error_exit_{rc}",point,number)

rounds = re.findall(r"Start (\d+)(?:st|nd|rd|th) optimization iteration",log)
counts = re.findall(r"OVERNIGHT_NATIVE_FINAL_DRC\s+(\d+)",log)
if not rounds or not counts or "OVERNIGHT_NATIVE_CONNECTIVITY 1" not in log:
    hold("native_checkpoint_needs_review",final)
done = int(rounds[-1])
count = int(counts[-1])
print(f"NATIVE_SAVED {done} {count}",flush=True)
board = final
if count == 0:
    hold("router_reported_DRC_zero",board,done,count)

publish("stage.txt","extension\n")
for n in range(done+1,LIMIT+1):
    ex = ROOT/"extension"
    log_path = ex/f"round-{n}.log"
    env = {"MORPH_RESUME_BOARD":str(board),"MORPH_RESUME_ACTION":"run","MORPH_RESUME_NEXT":str(n)}
    rc = run("e1-overnight-repair.tcl",log_path,env)
    new = ex/f"round-{n}.odb"
    matches = re.findall(fr"RESUME_ROUND_SAVED {n} (\d+)",log_path.read_text(errors="replace"))
    if rc or not new.is_file() or not matches:
        hold(f"extension_round_{n}_failed_exit_{rc}",board,n-1,count)
    board = new
    count = int(matches[-1])
    with (ROOT/"extension/rounds.txt").open("a") as receipts:
        receipts.write(f"{n} {count}\n")
    print(f"EXTENSION_SAVED {n} {count}",flush=True)
    if count == 0:
        hold("router_reported_DRC_zero",board,n,count)
hold("cumulative_round_limit",board,LIMIT,count)
