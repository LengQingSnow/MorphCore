"""MorphCore Studio: a loopback-only UI for the actual firmware + RTL simulation."""
import argparse
from datetime import datetime
import hashlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import threading
import time
from urllib.parse import urlsplit
import uuid
import webbrowser

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
MODEL = ROOT / "models/mnist"
sys.path.insert(0, str(MODEL))
import numpy as np
from check_frames import golden_from_frame
from mnist_model import MODES, packet, pixels, scale_weights
from train import load_data

METRICS = ("cycles", "npu_busy", "mem_wait", "gemm_macs", "dma_bytes", "bus_wait")
STATIC = {"/": ("index.html", "text/html"), "/ui.js": ("ui.js", "application/javascript"),
          "/ui.css": ("ui.css", "text/css")}
RUN_ID = re.compile(r"^\d{8}-\d{6}-[a-f0-9]{8}$")


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")


def parse_uart(text):
    expected = {"HIDDEN": 32, "SCORES": 10, "CLASS": 1, "METRICS": 6}
    fields = {}
    complete = False
    for line in text.splitlines():
        words = line.strip().split()
        if words == ["INFER", "OK"]:
            complete = True
        if words and words[0] in expected:
            key = words[0]
            if key in fields or len(words)-1 != expected[key] or not all(re.fullmatch("[a-fA-F0-9]{8}", w) for w in words[1:]):
                raise ValueError("UART 字段长度、格式或次数错误 " + key)
            values = [int(w, 16) for w in words[1:]]
            if key in ("HIDDEN", "SCORES"):
                values = [n - (1 << 32) if n >= 1 << 31 else n for n in values]
            fields[key] = values
    if not complete or fields.keys() != expected.keys() or not 0 <= fields["CLASS"][0] <= 9:
        raise ValueError("UART 缺少完整推理输出，或预测类别超出 0–9")
    return dict(hidden=fields["HIDDEN"], scores=fields["SCORES"], digit=fields["CLASS"][0],
                metrics=dict(zip(METRICS, fields["METRICS"])))


class Model:
    def __init__(self):
        self.meta = json.loads((MODEL/"evaluation.json").read_text(encoding="utf-8"))
        if hashlib.sha256((MODEL/"weights.npz").read_bytes()).hexdigest() != self.meta["weights_sha256"]:
            raise ValueError("训练权重 SHA-256 与评测记录不符")
        self.weights = {}
        with np.load(MODEL/"weights.npz") as weights:
            for mode, (_, b1, b2) in MODES.items():
                p = self.meta["modes"][mode]
                self.weights[mode] = (scale_weights(weights["w1"], b1, p["w1_pct"])[1],
                                      scale_weights(weights["w2"], b2, p["w2_pct"])[1])
        with load_data() as data:
            images, labels = data["x_test"][:3], data["y_test"][:3]
        self.samples = [dict(index=i, label=int(label), pixels=img.ravel().tolist())
                        for i, (img, label) in enumerate(zip(images, labels))]

    def frame(self, mode, raw):
        _, b1, _ = MODES[mode]
        p = self.meta["modes"][mode]
        return packet(mode, pixels(np.asarray(raw), b1), *self.weights[mode], p["shift1"], p["shift2"])


def wsl_path(path):
    path = path.resolve()
    if os.name != "nt":
        return str(path)
    if not re.fullmatch("[A-Za-z]:", path.drive):
        raise ValueError("WSL 挂载路径需要带盘符")
    return "/mnt/" + path.drive[0].lower() + path.as_posix()[2:]


def backend_command(frame, out):
    script = ROOT / "experiments/soc_system/run.sh"
    if not script.is_file():
        raise FileNotFoundError(str(script))
    cmd = ["bash", wsl_path(script), "infer", wsl_path(frame), wsl_path(out)]
    if os.name == "nt":
        cmd = ["wsl.exe", "-d", "OpenROAD-Ubuntu-22.04", "-u", "openroad", "--"] + cmd
    return cmd


def checked_input(model, payload):
    if not isinstance(payload, dict) or payload.get("mode") not in MODES:
        raise ValueError("请选择有效的精度")
    idx = payload.get("sample")
    if idx is None:
        buf = payload.get("pixels")
        if not isinstance(buf, list) or len(buf) != 784 or any(type(i) is not int or not 0 <= i <= 255 for i in buf):
            raise ValueError("画板需要 28 × 28 个 0–255 整数像素")
        return payload["mode"], buf, None
    if type(idx) is not int or idx not in (0, 1, 2):
        raise ValueError("样本只支持官方测试集索引 0、1、2")
    return payload["mode"], model.samples[idx]["pixels"], model.samples[idx]["label"]


class Runner:
    def __init__(self, model, runs):
        self.model, self.runs = model, runs
        self.lock = threading.Lock()
        self.active = None
        self.jobs = {}

    def start(self, payload):
        mode, raw, label = checked_input(self.model, payload)
        with self.lock:
            if self.active:
                raise RuntimeError("已有推理正在运行")
            key = datetime.now().strftime("%Y%m%d-%H%M%S-") + uuid.uuid4().hex[:8]
            out = self.runs/key
            out.mkdir(parents=True)
            state = dict(id=key, status="running", mode=mode, sample=payload.get("sample"), label=label)
            self.active = key
            self.jobs[key] = state
        threading.Thread(target=self.run, args=(state, raw, out), daemon=True).start()
        return state.copy()

    def get(self, key):
        if not RUN_ID.fullmatch(key):
            raise KeyError(key)
        with self.lock:
            if key in self.jobs:
                return self.jobs[key].copy()
        saved = self.runs/key/"result.json"
        if not saved.is_file():
            raise KeyError(key)
        return json.loads(saved.read_text(encoding="utf-8"))

    def run(self, initial, raw, out):
        state = initial.copy()
        try:
            frame = out/"frame.bin"
            frame.write_bytes(self.model.frame(state["mode"], raw))
            h, z = golden_from_frame(frame)
            state.update(bytes=frame.stat().st_size, sha256=hashlib.sha256(frame.read_bytes()).hexdigest(),
                         golden=dict(hidden=h, scores=z, digit=z.index(max(z))))
            cmd = backend_command(frame, out)
            write_json(out/"request.json", dict(mode=state["mode"], sample=state["sample"], label=state["label"], pixels=raw, command=cmd))
            started = time.perf_counter()
            with (out/"launch.log").open("wb") as log:
                execution = subprocess.run(cmd, stdout=log, stderr=subprocess.STDOUT, check=False)
            state["wall_seconds"] = round(time.perf_counter() - started, 4)
            uart = out/"uart.log"
            state["uart"] = uart.read_text(encoding="utf-8", errors="replace") if uart.is_file() else ""
            if execution.returncode:
                raise RuntimeError(f"后端脚本退出码 {execution.returncode}")
            measured = parse_uart(state["uart"])
            state["hardware"] = measured
            checks = dict(hidden=sum(a == b for a,b in zip(h, measured["hidden"])),
                          scores=sum(a == b for a,b in zip(z, measured["scores"])),
                          digit=measured["digit"] == state["golden"]["digit"])
            state["match"] = checks
            state["status"] = "passed" if checks == dict(hidden=32, scores=10, digit=True) else "mismatch"
        except Exception as exc:
            state.update(status="error", error=str(exc))
            log = out/"launch.log"
            if log.exists():
                state["launch_tail"] = log.read_text(encoding="utf-8", errors="replace")[-4000:]
        finally:
            try:
                write_json(out/"result.json", state)
            finally:
                with self.lock:
                    self.jobs[state["id"]] = state
                    self.active = None


class Handler(BaseHTTPRequestHandler):
    def reply(self, code, value, mime="application/json"):
        body = value if isinstance(value, bytes) else json.dumps(value, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", mime + "; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        path = urlsplit(self.path).path
        if path in STATIC:
            file, mime = STATIC[path]
            self.reply(200, (HERE/file).read_bytes(), mime)
        elif path == "/api/samples":
            self.reply(200, self.server.runner.model.samples)
        elif path == "/api/example":
            folder = HERE / "evidence/drawn-mixed"
            try:
                result = json.loads((folder/"result.json").read_text(encoding="utf-8"))
                request = json.loads((folder/"request.json").read_text(encoding="utf-8"))
                self.reply(200, dict(result=result, pixels=request["pixels"]))
            except FileNotFoundError:
                self.reply(404, {"error": "还没有已保存的浏览器演示"})
        elif path.startswith("/api/runs/"):
            try:
                self.reply(200, self.server.runner.get(path.rsplit("/", 1)[1]))
            except KeyError:
                self.reply(404, {"error": "找不到记录"})
        else:
            self.reply(404, {"error": "未找到"})

    def do_POST(self):
        host = self.headers.get("Host")
        origin = self.headers.get("Origin")
        if self.path != "/api/runs" or host not in (f"127.0.0.1:{self.server.server_port}", f"localhost:{self.server.server_port}"):
            return self.reply(404, {"error": "未找到"})
        if origin and origin not in (f"http://{host}",):
            return self.reply(403, {"error": "需要本机同源请求"})
        if self.headers.get_content_type() != "application/json":
            return self.reply(415, {"error": "需要 JSON 请求"})
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if not 1 <= size <= 8192:
                raise ValueError("请求大小不符")
            self.reply(202, self.server.runner.start(json.loads(self.rfile.read(size))))
        except (ValueError, TypeError) as exc:
            self.reply(400, {"error": str(exc)})
        except RuntimeError as exc:
            self.reply(409, {"error": str(exc)})


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("--port", type=int, default=8719)
    cli.add_argument("--open", action="store_true")
    args = cli.parse_args()
    server = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    server.runner = Runner(Model(), HERE/"runs")
    addr = f"http://127.0.0.1:{server.server_port}"
    print(addr, flush=True)
    if args.open:
        webbrowser.open(addr)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
