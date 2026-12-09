import json
from pathlib import Path
import re
import subprocess
import time

# Reuse the known report parser, validation and extraction path from the first screen.
driver = Path("/driver")
legacy = (driver/"closure-screen.py").read_text(encoding="utf-8")
helpers, _ = legacy.split("branches = sys.argv[1:]", 1)
start = helpers.index("                    if n == 5 and branch != ")
end = helpers.index("                if proc.poll() is not None:", start)
helpers = helpers[:start] + helpers[end:]
helpers = helpers.replace("/driver/closure-screen-route.tcl", "/driver/closure-repair-route.tcl")
helpers = helpers.replace("ROUNDS = (1, 5, 10, 15)", "ROUNDS = (1, 5)")
scope = {}
exec(compile(helpers, str(driver/"closure-screen.py"), "exec"), scope)

root = Path("/trial")
prior = Path("/prior")
plan = {
    "E0": "原尺寸、57% 起始密度、无留白",
    "E1": "起始 54.25%，无留白",
    "E2": "LB_ADDON 0.10，无留白",
    "E3": "全局与详细各留 1 site，修复 CTS 后合法化",
    "E3G": "仅全局留 1 site，修复全局布线末尾的电源行朝向",
    "E4": "全局与详细各留 2 sites",
    "E5": "LB_ADDON 0.10，加全局与详细各 1 site",
    "E6": "从 E0 全局布线副本对 1000–1100 × 500–600 µm 的 met1、met2 预留 10% 容量",
    "E7": "放宽北排 SRAM 之间的六块布局限制，保留北侧外缘限制",
    "E8": "复用 E0 的 GRT 检查点，详布种子 42，交换参数 or_k=1",
}


def progress(branch, stage):
    scope["publish"](root/"QUEUE-STATUS.json", json.dumps({"branch":branch,"stage":stage}, indent=2))
    print(branch, stage, flush=True)


def result_for(branch, parent):
    path = parent/branch/"screen-result.json"
    return json.loads(path.read_text()) if path.exists() else {}


def report(status):
    output = ["# MorphCore 全片 DRC 五轮对照", "", status, "",
              "E0、E1 复用首批已保存的报告。所有新增详布分支的上限均为第 5 轮。", "",
              "| 分支 | 实际改动 | 状态 | 第 1 轮 DRC | 第 5 轮 DRC | 第 5 轮原热点 | Setup／Hold 最差裕量 ns |",
              "|---|---|---|---:|---:|---:|---|"]
    ranked = []
    for branch, desc in plan.items():
        folder = prior if branch in {"E0","E1"} else root
        data = result_for(branch, folder)
        rows = {row["round"]: row for row in data.get("rounds", [])}
        r1, r5 = rows.get(1,{}), rows.get(5,{})
        slack = r5.get("worst_slack_ns", [])
        connection = data.get("final",{}).get("connectivity", [])
        if connection == ["1"] and len(slack) == 2 and min(map(float,slack)) >= 0 and "drc" in r5:
            ranked.append((r5["drc"], branch))
        state = data.get("status","排队")
        if state == "GRT failed":
            state = "前置阶段失败，详见 grt.log"
        if state == "DRT failed":
            state = "详布进程异常，详见 detail.log"
        if state == "DRT completed":
            state = "详布结束"
        if branch == "E0":
            state = "取已保存的第 5 轮"
        vals = [branch,desc,state,r1.get("drc","—"),r5.get("drc","—"),r5.get("hotspot_drc","—"),
                "／".join(slack) or "—"]
        output.append("| " + " | ".join(map(str, vals)) + " |")
    output += ["", "时序取实际寄生提取值。各分支的 TNS、连通性、逐层违例和用时见各分支 screen-result.json；失败分支保留完整日志。"]
    if status.startswith("已停止"):
        output += ["", "## 筛选判定", ""]
        if ranked:
            n, name = min(ranked)
            output.append(f"同时满足 10 ns setup／hold 及连通检查的候选中，{name} 第 5 轮违例最少，共 {n} 条。")
        else:
            output.append("本次没有同时满足 10 ns setup／hold 及连通检查的第 5 轮候选。")
    scope["publish"](root/"DRC-Closure-Report.md", "\n".join(output)+"\n")


def wait_initial(branch):
    until = time.monotonic() + 3*3600
    while not (root/branch/"grt.exit").is_file():
        if time.monotonic() >= until:
            raise TimeoutError(f"Initial repair did not publish GRT status for {branch}")
        time.sleep(15)
    time.sleep(1)


report("正在执行，表中只填写已落盘的结果。")
for branch in ("E3","E3G"):
    progress(branch,"等待修复后的 GRT 检查")
    wait_initial(branch)
# The GRT worker has now finished with both repair branches; route one at a time.
for branch in ("E3","E3G","E2","E4","E5","E6","E7","E8"):
    if branch not in {"E3","E3G"}:
        progress(branch,"准备布局及全局布线")
        subprocess.run(["bash", str(driver/"closure-repair-grt.sh"), branch], check=True)
    progress(branch,"开始第 5 轮上限详布")
    scope["run"](branch)
    report(f"{branch} 已出结果，后续仍在排队。")
progress(None,"五轮批次已停止")
report("已停止。各分支只推进到第 5 轮，或保留其前置阶段失败证据。")
