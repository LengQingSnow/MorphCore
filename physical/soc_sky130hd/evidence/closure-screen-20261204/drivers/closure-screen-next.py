from pathlib import Path
import json
import subprocess
import time

root = Path("/trial")
report = root/"DRC-Closure-Report.md"
first = ("E0", "E1", "E3")

def read_result(branch):
    path = root/branch/"screen-result.json"
    return json.loads(path.read_text()) if path.exists() else None

def eligible(candidate, base):
    candidate_five = next((r for r in candidate["rounds"] if r["round"] == 5), {})
    baseline_five = next((r for r in base["rounds"] if r["round"] == 5), {})
    timing = candidate["final"] if "final" in candidate else candidate_five
    slack = timing.get("worst_slack_ns", [])
    return "drc" in candidate_five and "drc" in baseline_five \
        and candidate_five["drc"] < baseline_five["drc"] \
        and timing.get("timing_state") == "extracted" and len(slack) == 2 and min(map(float, slack)) >= 0

def save(path, text):
    tmp = path.with_suffix(".tmp")
    tmp.write_text(text, encoding="utf-8")
    tmp.replace(path)

deadline = time.monotonic() + 30 * 3600
while time.monotonic() < deadline:
    states = [read_result(branch) for branch in first]
    if all(states) and report.exists() and "本批分支已结束" in report.read_text():
        break
    time.sleep(30)
else:
    save(root/"stage2-decision.md", "未收齐 E0／E1／E3 的结果，后续分支未启动。请查看容器状态和各分支日志。\n")
    raise SystemExit(1)

base, density, padding = states
receipt = root/"E0/screen-stop-receipt.txt"
if receipt.exists():
    details = dict(line.split("=", 1) for line in receipt.read_text().splitlines() if "=" in line)
    saved_round = details.get("last_saved_round", "10")
    base["status"] = f"stopped by user request, last saved round {saved_round}"
    save(root/"E0/screen-result.json", json.dumps(base, indent=2))
    body = report.read_text().replace("| E0 | 57.00% | DRT failed |", f"| E0 | 57.00% | 已停止，最后保存第 {saved_round} 轮 |")
    save(report, body)
chosen = []
next_density_ready = eligible(density, base)
if padding["status"] == "GRT failed":
    log = root/"E3/grt.log"
    if log.exists() and "Padding check failed" in log.read_text(errors="replace"):
        chosen.insert(0, "E3G")

note = "\n## 第二批筛选\n\n"
note += "筛选标准为第 5 轮全片 DRC 低于同模式 E0 的第 5 轮，并且提取后的 setup、hold 最差裕量均非负。\n\n"
note += "按用户要求，本轮先收齐候选的第 5 轮结果，E2 和 E5 等比较后再决定。"
if next_density_ready:
    note += " E1 已达到继续评估降密度的筛选标准。"
note += "\n"
old = report.read_text()
if not chosen:
    note += "E2 和 E5 未触发。先根据首批全片 DRC 和时序决定新的优化方向。\n"
    save(root/"stage2-decision.md", note)
    save(report, old + note)
    raise SystemExit(0)

note += "已触发 " + "、".join(chosen) + "。E3G 仅在全局布局使用左右各 1 site，详细布局维持 0，用来对照 E3 的 CTS 合法化失败。详布上限为第 5 轮。\n"
save(root/"stage2-decision.md", note)
save(root/"DRC-Closure-Batch1.md", old)
subprocess.run(["bash", "/driver/closure-screen-grt-next.sh", *chosen], check=True)
rc = subprocess.run(["python3", "-B", "/driver/closure-screen.py", *chosen]).returncode
if rc:
    note += f"\n第二批执行退出码 {rc}。详见各分支日志。\n"
new = report.read_text()
save(report, old + note + "\n" + new.replace("# MorphCore SoC 全片 DRC 对照报告", "### 第二批实测", 1))
raise SystemExit(rc)
