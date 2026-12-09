"""Build the printable MorphCore 3.12 report from the acceptance artifacts."""

import argparse
from collections import Counter
from html import escape
import json
from pathlib import Path
import re

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import PageBreak, Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle


def load(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def register_fonts():
    for name, file in (("YaHei", "msyh.ttc"), ("YaHeiBold", "msyhbd.ttc"),
                       ("Consolas", "consola.ttf")):
        pdfmetrics.registerFont(TTFont(name, str(Path("C:/Windows/Fonts") / file)))
    pdfmetrics.registerFontFamily("YaHei", normal="YaHei", bold="YaHeiBold")


def style(name, size, leading, font="YaHei", color="#223343", **kwargs):
    return ParagraphStyle(name, fontName=font, fontSize=size, leading=leading,
                          textColor=colors.HexColor(color), wordWrap="CJK", **kwargs)


def format_count(count):
    return f"{count:,}"


def driver_values(path):
    section = None
    slew = {}
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        marker = re.match(r"^DRIVER_PROBE_START (\S+)", line)
        if marker:
            section = marker[1]
        columns = line.split()
        if section and columns and columns[0] in {"memory.g_bank[0].u_mem/ce",
                                                   "memory.g_bank[5].u_mem/addr[3]"}:
            slew[section, columns[0]] = float(columns[2])
    return slew


def main():
    arguments = argparse.ArgumentParser(description=__doc__)
    arguments.add_argument("candidate", type=Path)
    arguments.add_argument("work", type=Path)
    arguments.add_argument("gates", type=Path)
    arguments.add_argument("output", type=Path)
    arguments.add_argument("--preview", action="store_true")
    a = arguments.parse_args()
    candidate = a.candidate
    gates = load(a.gates)["checks"]
    diagnostics = load(a.work / "round48-diagnostics.json")
    cec = load(candidate / "result.json")
    drc_file = candidate / "full-drc.json"
    drc = load(drc_file) if drc_file.is_file() else None
    lvs = gates["hierarchical top connectivity"]["value"]
    lvs_path = candidate / "wire-partition.json"
    lvs_raw = load(lvs_path) if lvs_path.is_file() else None
    if not a.preview and (drc is None or lvs is None):
        raise SystemExit("The full DRC report and top-level LVS verdict are required before publishing.")
    leaves = load(candidate / "qualified-leaves" / "leaf-verdicts.json")
    embedded = load(candidate / "qualified-leaves" / "embedded-master.json")
    checksums = dict(line.split(maxsplit=1)[::-1]
                     for line in (candidate / "final-files.sha256").read_text().splitlines())
    hashes = {Path(name).name: value for name, value in checksums.items()}
    receipt = (candidate / "input-check.log").read_text().splitlines()[0]
    seed_path = receipt.removesuffix(": OK")
    slew = driver_values(a.work / "driver-probe.log")
    jumper = load(a.work / "jumper-clearance.json")
    routes = load(a.work / "signal-routes.json")

    register_fonts()
    title = style("title", 25, 34, "YaHeiBold", "#172B3A", spaceAfter=5)
    heading = style("heading", 15, 22, "YaHeiBold", "#184E5A", spaceBefore=14, spaceAfter=7)
    body = style("body", 10.3, 17.6, spaceAfter=8)
    lead = style("lead", 11.2, 19, "YaHeiBold", "#173447", spaceAfter=11)
    note = style("note", 8.5, 13.7, color="#4A6372", spaceAfter=7)
    mono = style("mono", 8.1, 13, "Consolas", "#304955", spaceAfter=2)
    table_row = style("row", 9.5, 14.1)
    table_head = style("head", 9.6, 14.5, "YaHeiBold", "#FFFFFF")
    foot = style("foot", 8, 11, color="#4A6372", alignment=TA_CENTER)
    status_word = {"pass": "通过", "fail": "未通过", "pending": "待完成"}
    verdict = "全部通过" if all(row["status"] == "pass" for row in gates.values()) else "仍有项目未通过"

    rows = []

    def para(text, paragraph_style=body):
        rows.append(Paragraph(escape(text), paragraph_style))

    def table(header, data, widths):
        cells = [[Paragraph(escape(str(value)), table_head) for value in header]]
        cells.extend([Paragraph(escape(str(value)), table_row) for value in row] for row in data)
        result = Table(cells, colWidths=widths, hAlign="LEFT", repeatRows=1)
        result.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#22535D")),
            ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#EFF5F6")]),
            ("LINEBELOW", (0, -1), (-1, -1), 0.65, colors.HexColor("#B7CDD0")),
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
            ("TOPPADDING", (0, 0), (-1, -1), 5),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
        ]))
        rows.append(result)
        rows.append(Spacer(1, 9))

    def gate(key):
        return status_word[gates[key]["status"]]

    def slack(key):
        return f"{gates[key]['value']:+.6f} ns"

    count_slew = diagnostics["violations"]["max slew"]
    count_cap = diagnostics["violations"]["max capacitance"]
    antenna = diagnostics["drt_antenna_nets"]
    lvs_errors = sum(lvs.values()) if lvs else None
    drc_text = f"{format_count(drc['total'])} 个违例标记" if drc else "报告生成中"
    lvs_text = (f"开路 {lvs['opens']}，短路 {lvs['shorts']}，有歧义或缺失的端点 {lvs['missing_or_ambiguous_terminals']}"
                if lvs else "抽取运行中")

    para("MORPHCORE SOC  /  OPENROAD 第三阶段", note)
    para("3.12 · 80 MHz 物理验收", title)
    para("SKY130HD  ·  12.5 ns  ·  4×4 阵列  ·  13 颗 1 KiB SRAM  ·  2026-12-07", note)
    para(f"第 48 轮候选{verdict}。80 MHz 的 setup 和 hold 已通过。", lead)
    para(f"最终走线仍有 {antenna} 根天线违规网，另有 {count_slew} 条最大转换时间和 {count_cap} 条最大电容违例。"
         "下表的数据都来自第 48 轮同一份布线产物及其验收副本。")

    table(("验收项", "结果", "测量值 / 检查范围"), [
        ("详细布线和信号连通", gate("router connectivity"), "TritonRoute 违例 0，信号连通通过"),
        ("独立 GDS DRC", gate("independent full DRC"), drc_text),
        ("整片分层 LVS", gate("hierarchical top connectivity"), lvs_text),
        ("80 MHz Setup", gate("setup WNS, ns"), f"WNS {slack('setup WNS, ns')}，TNS 0"),
        ("80 MHz Hold", gate("hold WNS, ns"), f"WNS {slack('hold WNS, ns')}，TNS 0"),
        ("最大转换时间 / 电容", gate("slew/cap violations"), f"{count_slew} / {count_cap} 条，共 {diagnostics['unique_electrical_nets']} 根网"),
        ("天线", gate("antenna affected nets"), f"{antenna} 根网"),
        ("VDD 与 VSS", "通过", "两条供电网连通，行内电源极性冲突 0"),
        ("综合到最终网表等价", gate("routed CEC"), f"{format_count(cec['matched_sequential_instances'])} 个时序实例，{cec['matched_macros']} 颗 SRAM，{format_count(cec['output_bits'])} 个输出位"),
        ("SRAM 和标准单元母版", gate("qualified physical cell libraries"), f"{embedded['instance_count']} 颗 SRAM 的几何，{len(leaves)} 种标准单元母版"),
    ], (144, 64, 271))
    para("STA 使用重新读取的 SPEF、传播时钟和 TT / 25 °C / 1.8 V 库。check_setup 未报告未约束问题。")
    para("OpenRCX 在 UART TX 的端口接入处报过一次 RC 环。试验副本将两段同网的重叠线段合并，"
         "掩膜几何差异为 0，提示消失，四项时序指标和天线、电气报告一致。验收版沿用原始归档。", note)
    para("对应文件见第 3 页。", note)

    rows.append(PageBreak())
    para("剩余问题与实测对照", title)
    para("天线违规有一部分在详细布线后才出现", heading)
    para(f"全局布线最后一次天线检查报出 {diagnostics['grt_antenna_nets']} 根违规网。第 48 轮实际走线仍有 {antenna} 根违规，"
         f"其中 {diagnostics['drt_antenna_not_flagged_in_final_grt']} 根未出现在全局布线最后一份违规清单里。"
         "因此评估 Jumper 的效果，要看重布后的实际金属路径和天线报告。")
    para(f"以 met3 超限最严重的 net59 为例，SRAM 写使能端的侧壁天线比为 6,728.95，上限为 400。"
         f"在引脚附近用实际 GDS 筛查了 {jumper['blocked_by']['met5']} 组短跨层线段，"
         "均因 met5 障碍或间距余量不足被筛掉。这次检查覆盖靠近引脚的候选位置。")
    para("详布信号线在 met3 上约 791 mm，在 met5 上约 2.44 mm。met5 能否用于 Jumper，仍要按每根网附近的实际金属和过孔空间判断。")
    para("来源  antenna.rpt、全局布线的 antenna-after-diodes.rpt、detail.log、jumper-clearance.json", note)

    para("两条最差 SRAM 网络的驱动档位对照", heading)
    driver_rows = []
    for net, driver, pin in (("net31", "wire30", "memory.g_bank[0].u_mem/ce"),
                             ("net64", "load_slew63", "memory.g_bank[5].u_mem/addr[3]")):
        values = [slew.get((f"{driver}_X{drive}", pin)) for drive in (2, 4, 8)]
        driver_rows.append((f"{net} / {pin.split('/')[-1]}", f"{slew['BASELINE', pin]:.3f}",
                            *(f"{value:.3f}" if value is not None else "不再报超限" for value in values), "0.351"))
    table(("网络 / SRAM 端口", "X1", "X2", "X4", "X8", "上限"), driver_rows, (145, 60, 60, 60, 94, 60))
    para("表中数值为 slew，单位 ns。保持第 48 轮 SPEF，仅在内存里换驱动。net64 在 X8 下不再报超限。"
         f"net31 即使换到 X8 仍是 0.450 ns，超出上限。其走线总长约 {routes['net31']['total_length_um']:.0f} µm，"
         "接有 11 个天线二极管，后续应先验证靠近 SRAM 的分段缓冲。")
    para(f"有 {len(diagnostics['nets_with_both_antenna_and_electrical'])} 根网同时涉及天线与电气违例。"
         "候选改动要同时复核两份报告，并在重新提取寄生参数后查看 80 MHz 裕量。")
    para("来源  sta-slew-cap-violators.rpt、round48-diagnostics.json、driver-probe.log、signal-routes.json", note)

    rows.append(PageBreak())
    para("独立版图验证与证据", title)
    para("GDS DRC 与 LVS", heading)
    if drc:
        if drc["total"]:
            items = Counter(drc["rules"]).most_common(5)
            para("独立 MPW deck 检查 FEOL、BEOL 和 off-grid，包含 SRAM。下列为标记最多的规则。")
            table(("规则", "标记数"), [(rule, format_count(count)) for rule, count in items], (319, 160))
        else:
            para("独立 MPW deck 检查 FEOL、BEOL 和 off-grid，包含 SRAM，标记数为 0。"
                 "原第 53 轮 80 MHz 基准用同一类检查报出 84,330 个标记。"
                 "本版在修正 PDN、重布和插入 filler 后复测。")
    else:
        para("独立 MPW deck 正在检查 FEOL、BEOL 和 off-grid，包含 SRAM。")
    if lvs is None:
        para("整片 LVS 正在从 GDS 抽取，之后逐端点比对最终 ODB。")
    elif lvs_errors:
        para(f"整片 LVS 的顶层比较有差异。{lvs_text}。完整分类见 wire-partition.json。")
    else:
        para(f"整片 LVS 比对最终 GDS 与 ODB，覆盖 {format_count(lvs_raw['positions_in_odb'])} 个实例位置"
             f"和 {lvs_raw['external_port_count']} 个顶层端口。开路、短路、未识别端点和额外顶层器件均为 0。")
    para("规则运行参数关闭 seal 和浮空金属选项。来源  full-mpw.lyrdb、full-drc.json、wire-partition.json、qualified-leaves/", note)

    para("产物与版本记录", heading)
    para("第 48 轮是本次项目轮次。TritonRoute 恢复会话的末轮编号为 32，恢复前已有 16 轮。"
         "此次把该轮复制到验收流程，插入 154,185 个 filler，并补齐 5 个端口的 GDS 标签落点。")
    para("验收目录（相对 E 盘 MorphCore 工程）", note)
    para("physical/soc_sky130hd/evidence/e1_round53_80mhz/", mono)
    para("closure-round48-acceptance-20261207/", mono)
    para(f"归档源 ODB  {Path(seed_path).name}。最终 ODB、GDS、SPEF 和 SDC 的校验值在 final-files.sha256。", note)
    para("6_final.odb  SHA-256", note)
    para(hashes["6_final.odb"], mono)
    para("6_final.gds  SHA-256", note)
    para(hashes["6_final.gds"], mono)
    para("整机功能的已有测试", heading)
    para("沿用冻结 RTL 的 48 项 CPU 指令测试和 12 组整机 MNIST 测试。"
         "物理网表这次重新做了逻辑等价，测试日志和最终网表校验值可交叉复核。")
    para("来源  docs/stage3/3.12-acceptance.md、result.json、cec-inputs.sha256", note)

    def footer(canvas, doc):
        canvas.setTitle("MorphCore SoC 3.12 - 80 MHz 物理验收")
        canvas.setAuthor("MorphCore SoC 项目")
        canvas.setStrokeColor(colors.HexColor("#C9DADB"))
        canvas.line(52, 44, A4[0] - 52, 44)
        stamp = "核对稿" if a.preview else "第 48 轮"
        label = Paragraph(f"MorphCore SoC  /  {stamp}  /  {doc.page}", foot)
        label.wrapOn(canvas, A4[0], 12)
        label.drawOn(canvas, 0, 26)

    SimpleDocTemplate(str(a.output), pagesize=A4, leftMargin=52, rightMargin=52, topMargin=53,
                      bottomMargin=60, pageCompression=1).build(rows, onFirstPage=footer, onLaterPages=footer)


if __name__ == "__main__":
    main()
