import json
from pathlib import Path
import re
import sys


def parse_clock_report(path):
    text = path.read_text()
    if "CLOCK_STA_DONE" not in text:
        raise ValueError(f"Clock STA did not finish: {path}")
    times = {}
    regex = (
        r"^CLOCK_PIN_ARRIVAL (\S+) (\S+)\n"
        r"\(core_clock \^\) r ([\d.]+):([\d.]+) f ---:---\n"
        r"\(core_clock v\) r ---:--- f ([\d.]+):([\d.]+)"
    )
    for net, pin, *values in re.findall(regex, text, re.M):
        times.setdefault(net, {})["sram" if pin.endswith("/clk") else "driver"] = {
            "pin": pin,
            "arrivals_ns": dict(zip(("rise_min", "rise_max", "fall_min", "fall_max"), map(float, values))),
        }
    assert len(times) == 2
    for pins in times.values():
        assert pins.keys() == {"sram", "driver"}
        pins["wire_delay_ps"] = {
            edge: round((ns - pins["driver"]["arrivals_ns"][edge]) * 1000, 3)
            for edge, ns in pins["sram"]["arrivals_ns"].items()
        }
    clock_nets = sorted(times)
    a, b = (times[n]["sram"]["arrivals_ns"] for n in clock_nets)
    result = {
        "clock_nets": times,
        "sram_sink_skew_second_minus_first_ps": {edge: round((b[edge] - ns) * 1000, 3) for edge, ns in a.items()},
        "global_clock_skew_ns": {
            check: float(re.search(rf"^([-\d.]+) {check} skew$", text, re.M).group(1))
            for check in ("setup", "hold")
        },
    }
    result["full_sta_ns"] = {
        check: {"ws": float(ws), "tns": float(tns)}
        for check, ws, tns in re.findall(
            r"^worst slack (max|min) ([-\d.]+)\ntns (?:max|min) ([-\d.]+)$", text, re.M
        )
    }
    return result


folder = Path(sys.argv[1])
summary = {path.stem: parse_clock_report(path) for path in sorted(folder.glob("round-*.log"))}
print(json.dumps(summary, indent=2))
