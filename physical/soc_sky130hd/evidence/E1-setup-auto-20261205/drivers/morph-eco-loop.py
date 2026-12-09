import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import sys
import time

ROOT = Path("/trial")
SEED = Path("/checkpoint/round-53.odb")
OR = "/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad"
BASE = {"setup_wns": -0.757948, "setup_tns": -104.481583, "hold_wns": 0.128375, "hold_tns": 0.0, "drc": 0, "connectivity": 1}


def accepted(new, old):
    return (new["drc"] == 0 and new["connectivity"] == 1 and new["hold_wns"] >= 0
            and new["setup_wns"] >= old["setup_wns"] - 0.00001
            and new["setup_tns"] >= old["setup_tns"] - 0.005
            and (new["setup_wns"] >= old["setup_wns"] + 0.001 or
                 new["setup_tns"] >= old["setup_tns"] + 0.1))


def extend(best):
    return best["setup_wns"] >= BASE["setup_wns"] + 0.020 or best["setup_tns"] >= 0.95*BASE["setup_tns"]


def guide_blocks(lines):
    rows = iter(lines)
    for raw in rows:
        name = raw.strip()
        if not name:
            continue
        if next(rows).strip() != "(":
            raise ValueError(f"Invalid guide header for {name}")
        geometry = []
        for line in rows:
            if line.strip() == ")":
                break
            geometry.append(line)
        else:
            raise ValueError(f"Unterminated guide for {name}")
        if geometry:
            yield name, "".join(geometry)


def merge_guides(folder):
    live = set((folder/"live-net-names.txt").read_text().splitlines())
    dirty = set((folder/"reroute-net-names.txt").read_text().splitlines())
    if not dirty or not dirty <= live:
        raise ValueError("No usable set of changed nets")
    with (folder/"updated.guide").open() as stream:
        new = {n: g for n,g in guide_blocks(stream) if n in dirty}
    missing = dirty - new.keys()
    if missing:
        raise ValueError(f"GRT did not emit guides for {len(missing)} changed nets: {sorted(missing)[:8]}")
    kept = 0
    with (folder/"original.guide").open() as original, (folder/"merged.guide").open("w") as out:
        for name, geom in guide_blocks(original):
            if name in live and name not in dirty:
                out.write(f"{name}\n(\n{geom})\n")
                kept += 1
        for name in sorted(new):
            out.write(f"{name}\n(\n{new[name]})\n")
    print(f"ECO_GUIDES changed={len(dirty)} preserved={kept}", flush=True)
    return len(dirty)


def publish(name, text):
    file = ROOT/name
    tmp = file.with_suffix(".tmp")
    tmp.write_text(text, encoding="utf-8")
    tmp.replace(file)


def write_status(**keys):
    publish("status.json", json.dumps(keys, indent=2)+"\n")
    print(keys, flush=True)


def run(step, folder, board, max_iter=12, size_only=False):
    log = folder/(step+".log")
    env = dict(os.environ,ECO_INPUT=str(board),ECO_OUT=str(folder),ECO_MAX_ITER=str(max_iter),
               ECO_RESIZE_ONLY=str(int(size_only)))
    with log.open("w") as f:
        cmd = [OR, "-no_init", "-threads", "3", "-exit", f"/drivers/morph-eco-{step}.tcl"]
        return subprocess.run(cmd,env=env,stdout=f,stderr=subprocess.STDOUT).returncode


def number(text, pattern, cast=float):
    m = re.findall(pattern,text,re.M)
    if not m:
        raise ValueError(f"Missing {pattern}")
    return cast(m[-1])


def read_metrics(folder):
    sta = (folder/"sta.log").read_text(errors="replace")
    drt = (folder/"drt.log").read_text(errors="replace")
    return {
        "setup_wns": number(sta,r"^worst slack max ([-\d.]+)$"),
        "setup_tns": number(sta,r"^tns max ([-\d.]+)$"),
        "hold_wns": number(sta,r"^worst slack min ([-\d.]+)$"),
        "hold_tns": number(sta,r"^tns min ([-\d.]+)$"),
        "drc": number(drt,r"^ECO_DRT_FINAL_DRC (\d+)$",int),
        "connectivity": number(drt,r"^ECO_CONNECTIVITY (\d+)$",int),
    }


def digest(path):
    sha = hashlib.sha256()
    with path.open("rb") as f:
        for part in iter(lambda: f.read(1024*1024), b""):
            sha.update(part)
    return sha.hexdigest()


def report(rows, message):
    lines = ["# E1 第 53 轮后的自动 setup ECO","",message,"",
             "| 轮次 | 改布网数 | Setup WNS ns | Setup TNS ns | Hold WNS ns | DRC | 结果 |",
             "|---|---:|---:|---:|---:|---:|---|",
             "| 第 53 轮基准 | — | −0.757948 | −104.481583 | +0.128375 | 0 | 保存的起点 |"]
    for row in rows:
        d = row.get("metrics",{})
        vals = [row["round"],row.get("rerouted_nets","—"),d.get("setup_wns","—"),
                d.get("setup_tns","—"),d.get("hold_wns","—"),d.get("drc","—"),row["status"]]
        lines.append("| "+" | ".join(map(str,vals))+" |")
    publish("ECO-Report.md","\n".join(lines)+"\n")


def hold(reason, board, best, rows):
    tmp = ROOT/"last.tmp.odb"
    shutil.copyfile(board,tmp)
    tmp.replace(ROOT/"last.odb")
    sha = digest(ROOT/"last.odb")
    shutil.copyfile("/checkpoint/clock.sdc",ROOT/"last.sdc")
    publish("last.sha256",sha+"  last.odb\n")
    report(rows,"运行结束，正在转入暂停。原因为 "+reason+"。")
    write_status(state="ready_to_pause",reason=reason,best=best,round=len(rows))
    publish("hold-ready.json",json.dumps({"state":"ready_to_pause","reason":reason,
        "round":len(rows),"drc":best["drc"],"odb":"last.odb","sha256":sha},indent=2)+"\n")
    while True:
        signal.pause()


def wait_first(folder):
    deadline = time.monotonic()+3600
    receipt = folder/"edit.exit"
    while not receipt.is_file():
        if time.monotonic() >= deadline:
            raise TimeoutError("First ECO edit command did not publish an exit result")
        time.sleep(5)
    return int(receipt.read_text())


def attempt(n, board, failures):
    folder = ROOT/f"round-{n}"
    folder.mkdir(exist_ok=True)
    row = {"round":n, "input":str(board)}
    caps = (12, 18, 24, 36, 48)
    write_status(state="running",round=n,stage="setup_edit")
    rc = wait_first(folder) if n == 1 else run("edit",folder,board,caps[min(failures,4)],True)
    if rc:
        return dict(row,status=f"setup 编辑失败（{rc}）")
    if not (folder/"edited.odb").is_file():
        return dict(row,status="没有需要重布的改动")
    write_status(state="running",round=n,stage="routing_guides")
    try:
        row["rerouted_nets"] = merge_guides(folder)
    except ValueError as e:
        return dict(row,status=f"导引检查失败（{e}）")
    write_status(state="running",round=n,stage="detail_route",changed=row["rerouted_nets"])
    rc = run("drt",folder,folder/"edited.odb")
    if rc:
        return dict(row,status=f"增量详布或连通性失败（{rc}）")
    write_status(state="running",round=n,stage="post_route_sta")
    rc = run("sta",folder,folder/"routed.odb")
    if rc or "ECO_STA_DONE" not in (folder/"sta.log").read_text(errors="replace"):
        return dict(row,status="详布后 STA 失败")
    row["metrics"] = read_metrics(folder)
    return row


if sys.argv[1:] == ["--self-test"]:
    assert accepted(dict(BASE,setup_wns=-0.73,setup_tns=-103),BASE)
    assert not accepted(dict(BASE,setup_wns=-0.73,drc=1),BASE)
    assert not accepted(dict(BASE,setup_wns=-0.73,hold_wns=-0.01),BASE)
    assert not accepted(dict(BASE,setup_wns=-0.73,setup_tns=-105),BASE)
    assert extend(dict(BASE,setup_wns=-0.72))
    assert not extend(BASE)
    example = "a\n(\n1 2 3 4 met1\n)\nb\n(\n2 2 3 4 met2\n)\n"
    assert list(guide_blocks(example.splitlines(keepends=True)))[0] == ("a","1 2 3 4 met1\n")
    print("ECO acceptance and guide parser checks passed")
    raise SystemExit(0)

rows = []
best = BASE
board = SEED
failures = 0
report(rows,"正在执行首批五轮。")
n = 0
while True:
    n += 1
    try:
        row = attempt(n,board,failures)
    except (OSError, ValueError, TimeoutError) as e:
        row = {"round":n,"status":f"流程校验失败（{e}）"}
    new = row.get("metrics")
    if new and accepted(new,best):
        best = new
        board = ROOT/f"round-{n}"/"routed.odb"
        row["status"] = "接受"
        failures = 0
    else:
        if new:
            row["status"] = "回退，未通过时序／DRC 门槛"
        failures += 1
    rows.append(row)
    publish("rounds.json",json.dumps(rows,indent=2,ensure_ascii=False)+"\n")
    report(rows,f"已完成第 {n} 轮。")
    if best["setup_wns"] >= 0 and best["setup_tns"] == 0:
        hold("10 ns setup 与 hold 均通过，且布线器 DRC 为 0",board,best,rows)
    if n==5 and not extend(best):
        hold("五轮结果未达到自动续跑门槛",board,best,rows)
    if n>=5 and failures>=3:
        hold("连续三轮无可接受改善",board,best,rows)
