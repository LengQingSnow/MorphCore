from pathlib import Path
import json
import re
import time

root = Path("/trial")
report = root/"DRC-Closure-Report.md"
variant = "serial_m_rim_north_eco_10ns"

def last(grt_log, key):
    values = re.findall(r'"'+re.escape(key)+r'"\s*:\s*(-?[\d.eE+]+)', grt_log)
    return values[-1] if values else "—"

def row(s):
    f = s.get("final")
    if f and "drc" in f:
        return f
    return None

deadline = time.monotonic() + 41 * 3600
while time.monotonic() < deadline:
    note = root/"stage2-decision.md"
    if note.exists() and report.exists():
        text = report.read_text()
        stage2 = note.read_text()
        picked = re.search(r"已触发 ([A-Z0-9、]+)。", stage2)
        extras = picked[1].split("、") if picked else []
        if ("第二批实测" in text if extras else "第二批筛选" in text):
            break
    time.sleep(30)
else:
    raise SystemExit("The experiment did not publish the completion report within 41 hours.")

states = []
for name in ("E0", "E1", "E3", *extras):
    source = root/name/"screen-result.json"
    if source.exists():
        states.append(json.loads(source.read_text()))

lines = ["", "## 全局布线与最终结果", "",
         "| 分支 | GRT setup 最差裕量 ns | GRT TNS ns | GRT 线长 µm | 最终详布 DRC | 最终连通检查 |",
         "|---|---:|---:|---:|---:|---|"]
for state in states:
    name = state["branch"]
    folder = root/name
    grt_log = folder/"work/logs/sky130hd/morphcore_soc"/variant/"5_1_grt.json"
    grt = grt_log.read_text() if grt_log.exists() else ""
    d = row(state) or {}
    conn = d.get("connectivity", [])
    conn_text = "通过" if conn == ["1"] else "未通过" if conn == ["0"] else "无结果"
    items = [name, last(grt, "globalroute__timing__setup__ws"),
             last(grt, "globalroute__timing__setup__tns"), last(grt, "globalroute__global_route__wirelength"),
             d.get("drc", "—"), conn_text]
    lines.append("| " + " | ".join(map(str, items)) + " |")

ranked = []
for state in states:
    d = row(state)
    if d is None:
        continue
    slack = d.get("worst_slack_ns", [])
    if d.get("connectivity") == ["1"] and d.get("timing_state") == "extracted" and len(slack) == 2 and min(map(float, slack)) >= 0:
        ranked.append((d["drc"], state["branch"]))

lines.extend(["", "## 判定", ""])
if ranked:
    count, name = min(ranked)
    lines.append(f"符合本批连通性和 10 ns setup／hold 条件的分支中，{name} 的全片 DRC 最少，详布最终报告为 {count} 条。")
    base = row(states[0]) if states and states[0]["branch"] == "E0" else None
    if base and base["drc"] and name != "E0":
        improvement = (base["drc"]-count)/base["drc"]*100
        lines.append(f"比同模式 E0 的最终结果减少 {base['drc']-count} 条（{improvement:.1f}%）。")
    if count:
        lines.append("全片 DRC 清零尚未达到。")
    else:
        lines.append("路由器报告已清零，独立物理验证尚待执行。")
else:
    lines.append("没有分支同时满足可核对的详布报告、连通性及 10 ns 下的 setup／hold 条件。")
lines.append("评估依据为实际写出的同模式报告和检查点。原第 15 轮和后续增量第五轮保留作历史参照。")
content = report.read_text()
if "\n## 全局布线与最终结果\n" not in content:
    temp = report.with_suffix(".finalizing")
    hotspot = root/"GRT-Hotspot-Comparison.md"
    appendix = "\n" + hotspot.read_text(encoding="utf-8-sig") if hotspot.exists() else ""
    temp.write_text(content + "\n".join(lines) + "\n" + appendix, encoding="utf-8")
    temp.replace(report)
print("CLOSURE_REPORT_COMPLETE", flush=True)
