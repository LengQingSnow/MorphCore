import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time
from collections import Counter

ROOT = Path("/trial")
VARIANT = "serial_m_rim_north_eco_10ns"
SOC = Path("/morphcore/physical/soc_sky130hd")
sys.path.insert(0, str(SOC))
from route_marker_io import load_report, grid

ROUTER = ["/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad",
          "-no_init", "-threads", "3", "-exit", "/driver/closure-screen-route.tcl"]
ROUNDS = (1, 5, 10, 15)
HOT = (1200, 700)


def publish(path, contents):
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(contents, encoding="utf-8")
    tmp.replace(path)


def drc(branch, n):
    marks, digest = load_report(ROOT/branch/f"route_drc.rpt-{n}.rpt")
    tiles = Counter()
    layers = Counter()
    for key, count in marks.items():
        tiles[grid(key[-1])] += count
        layers[key[1]] += count
    worst_tile, worst_count = tiles.most_common(1)[0] if tiles else ((0, 0), 0)
    return {"branch": branch, "round": n, "drc": sum(marks.values()),
            "hotspot_drc": tiles[HOT], "worst_tile": str(worst_tile),
            "worst_tile_drc": worst_count, "layers": dict(layers), "report_sha256": digest}


def completed_report(branch, n, process):
    path = ROOT/branch/f"route_drc.rpt-{n}.rpt"
    if not path.is_file():
        return None
    first = path.stat().st_size
    time.sleep(0.8)
    if path.stat().st_size != first:
        return None
    try:
        row = drc(branch, n)
    except (OSError, ValueError):
        return None
    # After a live iteration, confirm the router has moved on and saved its snapshot.
    folder = ROOT/branch
    if process.poll() is None:
        head = (folder/"detail.log").read_text(errors="replace")
        if not re.search(fr"Start {n+1}(?:st|nd|rd|th)\s+optimization iteration", head):
            return None
    return row


def measure(branch, n, row, db):
    folder = ROOT/branch
    if not db.exists():
        row["timing_state"] = "snapshot unavailable"
        return
    stat_log = folder/f"sta-{n}.log"
    env = dict(os.environ, CLOSURE_BRANCH=str(folder), CLOSURE_STA_DB=str(db))
    with stat_log.open("w") as handle:
        rc = subprocess.run(ROUTER, env=env, stdout=handle, stderr=subprocess.STDOUT).returncode
    log = stat_log.read_text(errors="replace")
    row["timing_state"] = "extracted" if rc == 0 and "CLOSURE_STA_DONE" in log else f"error {rc}"
    row["connectivity"] = re.findall(r"CLOSURE_CONNECTIVITY (\S+)", log)
    row["worst_slack_ns"] = re.findall(r"worst slack(?: (?:max|min))?\s+([-\d.]+)", log, re.I)
    row["tns_ns"] = re.findall(r"(?:total negative slack|tns)(?: (?:max|min))?\s+([-\d.]+)", log, re.I)
    row["detailed_wire_length_line"] = [
        line for line in log.splitlines() if "total wire length" in line.lower()
    ]


def run(branch):
    folder = ROOT/branch
    if (folder/"screen-result.json").exists():
        return json.loads((folder/"screen-result.json").read_text())
    state = {"branch": branch, "rounds": [], "status": "starting"}
    state_file = folder/"screen-result.json"
    if (folder/"grt.exit").read_text().strip() != "0":
        state["status"] = "GRT failed"
        publish(state_file, json.dumps(state, indent=2))
        return state

    env = dict(os.environ, CLOSURE_BRANCH=str(folder))
    grt_logs = folder/"work/logs/sky130hd/morphcore_soc"/VARIANT
    gp_log = grt_logs/"3_3_place_gp.log"
    if gp_log.exists():
        state["initial_density"] = re.findall(r"global_placement -density ([\d.]+)", gp_log.read_text())
    start = time.monotonic()
    decided = False
    with (folder/"detail.log").open("w") as log:
        proc = subprocess.Popen(ROUTER, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            observed = {}
            while True:
                for n in ROUNDS:
                    if n in observed:
                        continue
                    row = completed_report(branch, n, proc)
                    if row is None:
                        continue
                    row["elapsed_s"] = round(time.monotonic()-start)
                    observed[n] = row
                    publish(folder/"rounds-live.json", json.dumps(list(observed.values()), indent=2))
                    print(branch, n, row["drc"], row["hotspot_drc"], flush=True)
                    if n == 5 and branch != "E0":
                        baseline_path = ROOT/"E0"/"route_drc.rpt-5.rpt"
                        if baseline_path.exists():
                            baseline = drc("E0", 5)
                            if row["drc"] >= baseline["drc"] and row["hotspot_drc"] >= baseline["hotspot_drc"] \
                                and row["worst_tile_drc"] >= baseline["worst_tile_drc"] and proc.poll() is None:
                                decided = True
                                proc.terminate()
                if proc.poll() is not None:
                    break
                time.sleep(15)
        finally:
            if proc.poll() is None:
                proc.terminate()
                proc.wait()
    state.update(status="screened out after round 5" if decided else "DRT completed" if proc.returncode == 0 else "DRT failed",
                 exit_code=proc.returncode, route_elapsed_s=round(time.monotonic()-start))
    for n, row in sorted(observed.items()):
        measure(branch, n, row, folder/"snapshots"/f"drt_iter{n}.odb")
        state["rounds"].append(row)
    final = folder/"snapshots"/"final.odb"
    if final.exists():
        state["final"] = {}
        final_report = folder/"route_drc.rpt"
        if final_report.exists():
            marks, _ = load_report(final_report)
            state["final"]["drc"] = sum(marks.values())
        measure(branch, "final", state["final"], final)
    publish(state_file, json.dumps(state, indent=2))
    return state


def report(states, note):
    headings = "# MorphCore SoC 全片 DRC 对照报告\n\n"
    headings += "历史参考为原第 15 轮 3,904 条和后续增量第五轮 3,759 条。"
    headings += "实验比较使用同一 floorplan、RTL、库、10 ns 和布线预算下的 E0。\n\n"
    headings += "| 实验 | 起始密度 | 详布状态 | 轮次 | 全片 DRC | 原热点 | 最大热点 | 最差裕量 ns（setup／hold） | TNS ns（setup／hold） | 详布累计秒数 |\n"
    headings += "|---|---:|---|---:|---:|---:|---:|---|---|---:|\n"
    for s in states:
        rows = s["rounds"] or [{}]
        density = s.get("initial_density", [])
        density = f"{float(density[-1])*100:.2f}%" if density else "待核对"
        for row in rows:
            slack = "／".join(row.get("worst_slack_ns", [])) or "待测"
            tns = "／".join(row.get("tns_ns", [])) or "待测"
            fields = [s["branch"], density, s["status"], row.get("round", "—"),
                      row.get("drc", "—"), row.get("hotspot_drc", "—"),
                      row.get("worst_tile_drc", "—"), slack, tns, row.get("elapsed_s", "—")]
            headings += "| " + " | ".join(map(str, fields)) + " |\n"
    headings += "\n" + note + "\n"
    headings += "\n每个分支的逐层统计、报告哈希及测量状态见各分支的 `screen-result.json`。"
    headings += "统计基于 TritonRoute 报告，快照的时序使用寄生提取。\n"
    publish(ROOT/"DRC-Closure-Report.md", headings)


def grt_wait(branch):
    folder = ROOT/branch
    deadline = time.monotonic() + 3 * 3600
    while not (folder/"grt.exit").exists():
        if time.monotonic() >= deadline:
            raise TimeoutError(f"No GRT exit receipt for {branch} within three hours")
        time.sleep(15)
    time.sleep(1)


branches = sys.argv[1:] or ["E0", "E1", "E3"]
states = []
report(states, "仍在执行。")
for branch in branches:
    grt_wait(branch)
for branch in branches:
    states.append(run(branch))
    report(states, "当前已汇总完成的分支，剩余分支仍在执行。")
report(states, "本批分支已结束。下一批根据相同轮次的全片结果和时序条件筛选。")
