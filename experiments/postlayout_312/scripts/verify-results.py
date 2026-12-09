"""Validate and summarize the saved local post-layout simulation evidence."""
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import sys


out = Path(sys.argv[1])
project = out.parents[1]
inputs = out / "windows-inputs"
reference = project / "experiments/soc_system/results/boot/uart.log"
functional = out / "icarus-functional"
timed = out / "modelsim-timed"
probe = out / "modelsim-sram-probe"


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        while data := stream.read(1024 * 1024):
            digest.update(data)
    return digest.hexdigest()


def read(path):
    return path.read_text(encoding="utf-8-sig", errors="strict")


def require_line(pattern, log):
    match = re.search(pattern, log, re.M)
    assert match, pattern
    return match


golden = read(reference)
assert golden == read(functional / "uart.log") == read(timed / "uart.log")
assert len(golden.splitlines()[1].split()) == 11 and golden.splitlines()[-1] == "BOOT OK"
zero_log = read(functional / "sim.log")
timed_bytes = (timed / "sim.log").read_bytes()
# Windows PowerShell may save a redirected native transcript as UTF-16 with a BOM.
timed_log = timed_bytes.decode("utf-16" if timed_bytes.startswith(b"\xff\xfe") else "utf-8-sig")
probe_bytes = (probe / "sim.log").read_bytes()
probe_log = probe_bytes.decode("utf-16" if probe_bytes.startswith(b"\xff\xfe") else "utf-8-sig")
finish_pattern = r"POSTLAYOUT_BOOT_PASS checks=3 gemm_words=10 finish_ns=([0-9.]+)"
zero_time = float(require_line(finish_pattern, zero_log)[1])
timed_time = float(require_line(finish_pattern, timed_log)[1])
assert "SDF Backannotation Successfully Completed." in timed_log
assert "SDF Backannotation Successfully Completed." in probe_log
assert "** Error" not in timed_log and "** Fatal" not in timed_log
assert "** Error" not in probe_log and "** Fatal" not in probe_log
assert not re.search(r"\b(?:Timing violation|Failed to find matching specify|Failed to annotate)", timed_log, re.I)
require_line(r"# Errors: 0, Warnings: \d+", timed_log)
require_line(r"# Errors: 0, Warnings: 0", probe_log)
root_a = int(require_line(r"TIMING_PROBE clk_i_to_root_A_ps=(\d+)", timed_log)[1])
root_x = int(require_line(r"TIMING_PROBE clk_i_to_root_X_ps=(\d+)", timed_log)[1])
assert (root_a, root_x) == (34, 218)
ram_rise = int(require_line(r"SRAM_BANK0_CLK_TO_DOUT0 value=1 delay_ps=(\d+)", probe_log)[1])
ram_fall = int(require_line(r"SRAM_BANK0_CLK_TO_DOUT0 value=0 delay_ps=(\d+)", probe_log)[1])
assert (ram_rise, ram_fall) == (3347, 3373)
assert "SRAM_SDF_PROBE_PASS" in probe_log
assert (probe / "macro-probe.vcd").stat().st_size > 500

warn = Counter(re.findall(r"# \*\* Warning[^\n]*?\(vsim-SDF-(\d+)\)", timed_log))
assert warn == {"3438": 9}, warn
with (inputs / "6_final.tt.sdf").open(encoding="utf-8") as stream:
    counts = Counter(
        match[1] for line in stream
        if (match := re.match(r"\s*\((IOPATH|INTERCONNECT|SETUP|HOLD|WIDTH|PERIOD|SETUPHOLD|RECREM|RECOVERY|REMOVAL) ", line))
    )
assert counts["IOPATH"] > 100000 and counts["INTERCONNECT"] > 100000
fingerprints = {name: sha256(inputs / name) for name in
                ("6_final.v", "6_final.tt.sdf", "primitives.v", "sky130_fd_sc_hd.v",
                 "sky130-modelsim.v", "sram22_256x32m4w8.v", "sram22-specify.v")}
assert fingerprints["6_final.v"] == "27e78609e94cfdca3c660ca4bd50067c5c14aa3d5f95ff8831464736fd8c9775"
assert fingerprints["6_final.tt.sdf"] == "e93378ee0392c6ef531652b4b09e44801b6fd6645c4d2be26bc9a4c22d317ad2"
result = {
    "scope": "final routed SoC UART boot and 2x3 by 3x5 GEMM",
    "clock_period_ns": 12.5,
    "process": "SKY130HD TT, 25 C, 1.8 V",
    "cases": {"gate_functional_icarus": "PASS", "gate_timed_modelsim_typ": "PASS", "sram_direct_sdf_probe": "PASS"},
    "boot_ns_until_final_uart_sample": {"functional": zero_time, "timed": timed_time},
    "clock_interconnect_ps": root_a,
    "first_clock_buffer_arc_ps": root_x - root_a,
    "sram_bank0_clk_to_dout0_ps": {"rise": ram_rise, "fall": ram_fall},
    "sdf_record_counts": counts,
    "sdf_warnings_by_code": warn,
    "runtime_timing_violation_diagnostics": 0,
    "uart_sha256_normalized_lf": hashlib.sha256(golden.encode()).hexdigest(),
    "inputs_sha256": fingerprints,
}
(out / "result.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
print(json.dumps(result, indent=2))
