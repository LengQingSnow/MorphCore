#!/usr/bin/env python3
"""Reproducible ModelSim OpenFrame test. Python 3.10+, standard library only."""
import argparse
import collections
import ctypes
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
DEFAULT_ROOT = HERE.parents[1]


def digest(p):
    sha = hashlib.sha256()
    with p.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1 << 20), b""):
            sha.update(chunk)
    return sha.hexdigest()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def single_cpu():
    # Changes only this process and its new children.
    if os.name == "nt":
        k = ctypes.WinDLL("kernel32", use_last_error=True)
        mask, system = ctypes.c_size_t(), ctypes.c_size_t()
        me = ctypes.c_void_p(-1)
        if not k.GetProcessAffinityMask(me, ctypes.byref(mask), ctypes.byref(system)):
            raise ctypes.WinError(ctypes.get_last_error())
        if not k.SetProcessAffinityMask(me, ctypes.c_size_t(mask.value & -mask.value)):
            raise ctypes.WinError(ctypes.get_last_error())
    elif hasattr(os, "sched_setaffinity"):
        os.sched_setaffinity(0, {min(os.sched_getaffinity(0))})


def gold_uart():
    # Independent signed dot products from firmware/apps/main.c, boot_test.
    left = [[1,-2,3],[-4,5,6]]
    right = [[1,2,-3,4,5],[-1,0,1,0,-2],[2,1,3,1,1]]
    words = [sum(x*y for x,y in zip(row,col)) for row in left for col in zip(*right)]
    text = "GPIO 0000003c\nGEMM " + " ".join(f"{w & 0xffffffff:08x}" for w in words)
    return words, (text + "\nBOOT OK\n").encode("ascii")


def check_logs(sim, uart, args):
    words, expected = gold_uart()
    require(uart == expected, f"UART disagrees with independent GEMM calculation: {uart!r}")
    require("Errors: 0," in sim and not re.search(r"(?i)\*\* (fatal|error)|timing violation|\$(?:setup|hold|width|period|recovery|removal)\(",sim),
            "Simulator failure or timing check violation")
    require("PADS_PASS pads=44 walking_gpio_inputs=8 rx_pull=1 reset_gpio=00 idle_tx=1" in sim,
            "Pad checks missing")
    require(f"CLOCK period_ps={args.period_ps} " in sim, "Unexpected simulation clock")
    require(re.findall(r"CREDIT cycle=\d+ id=(\d+) byte=e1 rx_sent=(\d+)",sim) == [("1","0"),("2","32")],
            "Missing or unexpected UART credits")
    require(not args.frame or "FRAME_PASS " in sim, "Frame reset or supply check missing")
    require("DMA_PASS transfers=2 bank4_words=3 bank8_words=6 bytes=36" in sim and
            sim.count("DMA_WRITE cycle=")==9 and sim.count("DMA_DONE cycle=")==2,
            "Missing DMA or SRAM observations")
    if args.sdf:
        require("SDF_PROBE pad0_to_bank4_clk_ps=" in sim,"Missing clock path delay")
        require("SDF Backannotation Successfully Completed" in sim, "SDF was not applied")
    hits = re.findall(r"OPENFRAME_BOOT_PASS checks=3 gemm_words=10 gpio_in=3c gpio_out=51 "
                      r"rx_bytes=32 credits=2 tx_bytes=(\d+) cycles=(\d+)",sim)
    require(len(hits)==1 and int(hits[0][0])==len(expected)+2, "Completion marker missing or invalid")
    warnings = collections.Counter(re.findall(r"\((vopt-\d+|vsim-(?:SDF-)?\d+)\)", line)[0]
                                   if re.search(r"\((vopt-\d+|vsim-(?:SDF-)?\d+)\)", line) else "other"
                                   for line in sim.splitlines() if "** Warning" in line)
    pins = collections.Counter(re.findall(r"Missing connection for port '(\w+)'",sim))
    return dict(cycles=int(hits[0][1]), gemm_signed=words, tx_bytes=int(hits[0][0]),
                uart_rx_block=32, credits=2, dma_transfers=2, dma_bytes=36, warnings=dict(warnings), unconnected_ports=dict(pins))



class WindowsMemory:
    """Optional private-commit cap for this regression and its subprocesses."""
    class Limits(ctypes.Structure):
        _fields_ = [("process_time",ctypes.c_int64),("job_time",ctypes.c_int64),
                    ("flags",ctypes.c_uint32),("minimum_ws",ctypes.c_size_t),
                    ("maximum_ws",ctypes.c_size_t),("active",ctypes.c_uint32),
                    ("affinity",ctypes.c_size_t),("priority",ctypes.c_uint32),
                    ("scheduling",ctypes.c_uint32)]

    class Extended(ctypes.Structure):
        pass

    def __init__(self, mib):
        self.Extended._fields_ = [("base",self.Limits),("io",ctypes.c_uint64*6),
                                   ("proc_mem",ctypes.c_size_t),("job_mem",ctypes.c_size_t),
                                   ("peak_proc",ctypes.c_size_t),("peak_job",ctypes.c_size_t)]
        self.k = ctypes.WinDLL("kernel32",use_last_error=True)
        self.k.CreateJobObjectW.restype = ctypes.c_void_p
        self.job = ctypes.c_void_p(self.k.CreateJobObjectW(None,None))
        if not self.job:
            raise ctypes.WinError(ctypes.get_last_error())
        self.info = self.Extended()
        if mib:
            self.info.base.flags = 0x200
            self.info.job_mem = mib*1024*1024
            if not self.k.SetInformationJobObject(self.job,9,ctypes.byref(self.info),ctypes.sizeof(self.info)):
                raise ctypes.WinError(ctypes.get_last_error())
        if not self.k.AssignProcessToJobObject(self.job,ctypes.c_void_p(-1)):
            raise ctypes.WinError(ctypes.get_last_error())

    def peak(self):
        if not self.k.QueryInformationJobObject(self.job,9,ctypes.byref(self.info),ctypes.sizeof(self.info),None):
            raise ctypes.WinError(ctypes.get_last_error())
        return round(self.info.peak_job/1048576,1)

class Simulation:
    def __init__(self, args, tmp):
        self.args, self.tmp = args, tmp
        self.root = args.project.resolve()
        self.support = HERE/"models"
        self.out = args.output.resolve()/args.name
        self.out.mkdir(exist_ok=True, parents=True)
        self.inputs = {}
        self.edits = {}
        self.env = dict(os.environ, TMP=str(tmp), TEMP=str(tmp), TMPDIR=str(tmp), OMP_NUM_THREADS="1")
        self.compilelog = self.out/"compile.log"
        self.compilelog.write_text("", encoding="utf8")
        self.result = self.out/"result.json"
        self.save(dict(pass_all=False, state="started"))
        for old in ("sim.log","uart.log"):
            (self.out/old).unlink(missing_ok=True)

    def save(self, data):
        self.result.write_text(json.dumps(data, indent=2) + "\n",encoding="utf8")

    def named(self, p):
        p = Path(p).resolve()
        for base, ident in [(HERE,"<dv>"), (self.root,"<project>")]:
            if p.is_relative_to(base):
                return ident + "/" + p.relative_to(base).as_posix()
        return p.as_posix()

    def source(self, p):
        p = Path(p).resolve()
        self.inputs[self.named(p)] = digest(p)
        return p

    def adapt(self, p, name, func):
        text = self.source(p).read_text(encoding="utf-8")
        cooked = func(text)
        if text == cooked:
            return p
        copy = self.tmp/name
        copy.write_text(cooked, encoding="utf-8", newline="\n")
        self.edits[name] = {"source": self.named(p),"compiled_sha256":digest(copy)}
        return copy

    def run(self, cmd, simulation=False):
        argv = [v.as_posix() if isinstance(v,Path) else str(v) for v in cmd]
        capture = self.tmp/("sim.raw" if simulation else "cmd.raw")
        with capture.open("wb") as f:
            proc = subprocess.run(argv, cwd=self.tmp, env=self.env, stdout=f, stderr=subprocess.STDOUT)
        log = capture.read_text(errors="replace")
        for folder, label in [(self.tmp,"<scratch>"), (HERE,"<dv>"),(self.root,"<project>")]:
            log = log.replace(str(folder),label).replace(folder.as_posix(), label)
        # Trim only simulator legal banner lines, retaining diagnostics and versions.
        log = "\n".join(row for row in log.splitlines() if not row.startswith("# //")) + "\n"
        if simulation:
            (self.out/"sim.log").write_text(log, encoding="utf8")
            if (self.tmp/"uart.log").exists():
                shutil.copyfile(self.tmp/"uart.log",self.out/"uart.log")
        else:
            with self.compilelog.open("a",encoding="utf8") as f:
                f.write(log)
        if proc.returncode:
            print("\n".join(log.splitlines()[-20:]),file=sys.stderr)
            raise RuntimeError(f"{Path(argv[0]).name} failed, see {self.out}")
        return log

    def tool(self, name):
        return Path(self.args.bin)/name if self.args.bin else name

    def vlog(self, sources, defines=(), sv=True):
        cmd = [self.tool("vlog"), "-work","work", "-timescale","1ns/1ps"]
        if sv:
            cmd.append("-sv")
        cmd.extend("+define+" + x for x in defines)
        cmd += ["+incdir+" + HERE.as_posix()]
        self.run(cmd + sources)

    @staticmethod
    def explicit_wires(text):
        # ModelSim 2020.4 requires explicit ANSI port nets under default_nettype none.
        return re.sub(r"(?m)^([ \t]*)(input|inout|output)[ \t]+(?![ \t]|wire\b|reg\b|logic\b)",
                      r"\1\2 wire ", text)

    def compile_frame(self):
        refs = self.support/"pdk"
        gl = self.support/"caravel"/self.args.harness
        rtl = self.support/"caravel/rtl"
        # Distinguish the harness' powered HD cells from the core's signal-only views.
        def frame_names(text):
            if self.args.mode=="rtl":
                return text
            return text.replace("sky130_fd_sc_hd__", "frame_sky130_fd_sc_hd__").replace(
                "sky130_ef_sc_hd__","frame_sky130_ef_sc_hd__")
        def pdk_compat(text):
            return frame_names(text).replace("`default_nettype none","`default_nettype wire")
        files = []
        for lib, rels in [
            ("sky130_fd_sc_hd", ("primitives.v","sky130_fd_sc_hd.v")),
            ("sky130_fd_sc_hvl", ("primitives.v","sky130_fd_sc_hvl.v")),
            ("sky130_fd_io", ("sky130_fd_io.v","sky130_ef_io.v"))]:
            if not self.args.frame and (lib!="sky130_fd_sc_hd" or self.args.mode=="gl"):
                continue
            for rel in rels:
                files.append(self.adapt(refs/lib/rel, "f_"+lib+"_"+rel, pdk_compat))
        if not self.args.frame:
            if files:
                self.vlog(files,["USE_POWER_PINS","FUNCTIONAL","UNIT_DELAY="],sv=False)
            return
        pads = self.source(rtl/"pads.v").read_text() if self.args.harness=="rtl" else ""
        for f in ("user_id_programming.v","constant_block.v","xres_buf.v",
                  "chip_io_openframe.v","caravel_openframe.v"):
            files.append(self.adapt(gl/f, "f_"+f,
                (lambda text: (pads if f=="chip_io_openframe.v" else "") + self.explicit_wires(frame_names(text))) if self.args.harness=="rtl" else frame_names))
        files.append(self.adapt(rtl/"simple_por.v","por.v",self.explicit_wires))
        self.vlog(files, ["USE_POWER_PINS","FUNCTIONAL","UNIT_DELAY=", "OPENFRAME_IO_PADS=44",
                          "MPRJ_IO_PADS_1=19","MPRJ_IO_PADS_2=19"],sv=False)

    def compile_design(self):
        a = self.args
        v = self.root/"verilog"
        rtl, gl = v/"rtl", v/"gl"
        core = self.source(a.core if a.core else {
            "rtl":rtl/"morphcore_soc.v","gl":gl/"morphcore_soc.v",
            "signal":gl/"signal_only/morphcore_soc.v"}[a.mode])
        wrapper = self.source(a.wrapper if a.wrapper else (rtl if a.mode=="rtl" else gl)/"openframe_project_wrapper.v")
        require(self.source(HERE/"reference-uart.txt").read_bytes().replace(b"\r\n",b"\n")==gold_uart()[1],
                "Frozen boot UART mismatch")
        self.source(HERE/"run.py")
        self.source(HERE/"pin-map.csv")
        tb = self.source(HERE/"tb_openframe.sv")
        sram = self.source(rtl/"sram22_256x32m4w8.v")
        powered = a.mode=="gl"
        self.powered = powered
        is_rtl = a.mode=="rtl"
        if a.frame:
            self.source(HERE/"frame_adapter.svh")
            manifest = json.loads(self.source(HERE/"frame_manifest.json").read_text())
            for name,sha in manifest["model_sha256"].items():
                require(digest(HERE/name)==sha, "Pinned harness model changed: "+name)
        self.run([self.tool("vlib"),"work"])
        self.compile_frame()
        with core.open(encoding="utf8") as f:
            head = f.read(16384)
        if not is_rtl:
            match = re.search(r"\bmodule\s+morphcore_soc\s*\((.*?)\);",head,re.S)
            require(match, "Missing morphcore_soc module header")
            pins = set(re.findall(r"[a-zA-Z_]\w*",match[1]))
            expected = {"clk_i","rst_ni","uart_rx_i","uart_tx_o","gpio_i","gpio_o"}
            require(pins==expected | ({"VDD","VSS"} if powered else set()),
                    f"Incorrect {a.mode} core ports: {sorted(pins)}")
            hd = self.support/"pdk/sky130_fd_sc_hd"
            def fix_lib(text):
                text = text.replace("`default_nettype none","`default_nettype wire")
                if a.sdf:
                    require("sky130_fd_sc_hd__lpflow_bleeder_1 " not in core.read_text(),
                            "Cannot adapt bleeder specify section while cell is in use")
                    text = text.replace("(SHORT => VPWR) = (0:0:0,0:0:0,0:0:0,0:0:0,0:0:0);",
                                        "// ModelSim compatibility for unused bleeder model.")
                return text
            cells = self.adapt(hd/"sky130_fd_sc_hd.v","hd.v",fix_lib)
            files = [self.source(hd/"primitives.v"), cells]
            # In the functional HD view, break same-slot races between UDP Q and
            # the SRAM's posedge sampler. 1 ps is one tick, not a physical delay.
            # The SDF branch leaves the timing view unchanged.
            defs = (["USE_POWER_PINS"] if powered else []) + ([] if a.sdf else ["FUNCTIONAL","UNIT_DELAY=#0.001"])
            self.vlog(files,defs)
            if a.sdf:
                sdf = self.source(a.sdf)
                op = gzip.open if sdf.suffix==".gz" else open
                with op(sdf,"rb") as f, (self.tmp/"6_final.tt.sdf").open("wb") as target:
                    shutil.copyfileobj(f,target)
                shutil.copyfile(sram,self.tmp/sram.name)
                script = self.source(HERE/"prepare-sram-timing.py")
                self.run([sys.executable,script,self.tmp])
                sram = self.tmp/"sram22-specify.v"
                self.edits[sram.name] = {"compiled_sha256":digest(sram)}
        text = wrapper.read_text()
        src_wrapper = "CF_gpio_config" in text
        if not src_wrapper and not powered and ".VDD(" in text:
            def core_ports(s):
                x,n = re.subn(r"(module\s+morphcore_soc\s*\()([^;]*?)(\);)",
                              r"\1VDD, VSS, \2\3\n inout wire VDD, VSS;", s)
                require(n == 1,"Expected exactly one morphcore_soc header")
                return x
            compiled_core = self.adapt(core,"core_ports.v",core_ports)
        else:
            compiled_core = core
        custom=[] if a.mode=="rtl" else [self.source(gl/"morph_leaf_x32.v")]
        self.vlog([sram,*custom,compiled_core],["USE_POWER_PINS"] if powered else [])
        defs = ["OPENFRAME_IO_PADS=44","USE_POWER_PINS"]
        if not powered:
            defs.append("MORPHCORE_CORE_LOGIC_SIM")
        src = rtl if src_wrapper else gl
        if a.mode=="signal":
            # Only wrapper cells need the powered HD view in signal-only mode.
            wrapper_model = self.adapt(wrapper,"wrapper_pg.v",
                                       lambda s:s.replace("sky130_fd_sc_hd__","frame_sky130_fd_sc_hd__"))
        else:
            wrapper_model = wrapper
        self.vlog([self.source(self.root/"ip/CF_gpio_config/rtl/CF_gpio_config.v"),
                   self.source(src/"vccd1_connection.v"),self.source(src/"vssd1_connection.v"),
                   wrapper_model],defs)
        self.vlog([tb], ["TB_POWER_PINS"] + (["FULL_FRAME"] if a.frame else [])
                  + ([] if is_rtl else ["GL_CORE"]) + (["WATCH_SDF"] if a.sdf else []))
        return core, wrapper

    def execute(self):
        a = self.args
        core, wrapper = self.compile_design()
        cmd = [self.tool("vsim"),"-batch","-t","1ps","-onfinish","stop"]
        if a.sdf:
            inst = "frame/user_project/mprj" if a.frame else "dut/mprj"
            cmd += ["-sdftyp",f"/tb_openframe/{inst}=6_final.tt.sdf"]
        cmd += ["-do","onerror {quit -code 1}; run -all; quit -code 0",
                "work.tb_openframe",f"+half_ps={a.period_ps//2}",f"+cycles={a.cycles}"]
        log = self.run(cmd,simulation=True)
        print("\n".join(row for row in log.splitlines() if re.match(
            r"# (?:CLOCK |PADS_PASS|FRAME_|DMA_|SDF_PROBE |UART |CREDIT |OPENFRAME_|Errors:|\*\* (?:Fatal|Error))", row)))
        data = check_logs(log, (self.out/"uart.log").read_bytes(), a)
        for key, before in self.inputs.items():
            path = Path(key.replace("<project>",self.root.as_posix()).replace("<dv>",HERE.as_posix()))
            require(before == digest(path), f"Input changed during run: {key}")
        logs = {p:digest(self.out/p) for p in ("compile.log","sim.log","uart.log")}
        self.save(dict(pass_all=True, core_mode=a.mode, full_frame=a.frame, period_ps=a.period_ps,
                       harness=a.harness, powered_core=self.powered, peak_job_MiB=a.job.peak() if a.job else None,
                       frequency_mhz=1000000/a.period_ps, uart_baud=1e12/a.period_ps/32,
                       timing="core-only SDF typ" if a.sdf else "functional",
                       functional_udp_delay_ps=1 if not a.sdf and a.mode in ("gl","signal") else None,
                       core=self.named(core), wrapper=self.named(wrapper),
                       inputs_sha256=self.inputs, temporary_models=self.edits,
                       outputs_sha256=logs, **data))
        print("PASS",self.result)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode",choices=["rtl","gl","signal"])
    parser.add_argument("--name",help="output directory name under dv/evidence")
    parser.add_argument("--project",type=Path,default=DEFAULT_ROOT)
    parser.add_argument("--output",type=Path,default=HERE/"results")
    parser.add_argument("--memory-mib",type=int,default=0, help="Windows job commit limit, 0 for no additional limit")
    parser.add_argument("--bin",default=os.getenv("MODELSIM_BIN"),help="ModelSim bin directory")
    parser.add_argument("--harness",choices=["rtl","gl","wrapper"],help="default is rtl with RTL and gl with gate netlists")
    parser.add_argument("--core",type=Path,help="override SoC RTL or netlist")
    parser.add_argument("--wrapper",type=Path,help="override project wrapper RTL or powered export")
    parser.add_argument("--period-ps",type=int,default=20000)
    parser.add_argument("--cycles",type=int,default=160000)
    parser.add_argument("--sdf",type=Path,help="core-only timing annotation, .sdf or .sdf.gz")
    args = parser.parse_args()
    args.harness = args.harness or ("rtl" if args.mode=="rtl" else "gl")
    args.frame = args.harness != "wrapper"
    args.name = args.name or args.harness + "-" + args.mode + ("-timed" if args.sdf else "")
    require(re.fullmatch("[A-Za-z0-9][A-Za-z0-9_-]*",args.name),"Invalid evidence label")
    require(args.period_ps > 0 and args.period_ps%2==0 and args.cycles>0, "Use positive cycles and even period in ps")
    require(not args.sdf or args.mode!="rtl","SDF requires gate netlist")
    single_cpu()
    args.job = WindowsMemory(args.memory_mib) if os.name=="nt" else None
    with tempfile.TemporaryDirectory(prefix=".modelsim-",dir=HERE) as td:
        sim = Simulation(args,Path(td))
        try:
            sim.execute()
        except Exception as error:
            sim.save(dict(pass_all=False,error=str(error),inputs_sha256=sim.inputs))
            raise
        finally:
            if args.job:
                print("Peak job commit MiB",args.job.peak())


if __name__ == "__main__":
    main()
