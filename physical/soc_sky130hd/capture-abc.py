#!/usr/bin/env python3
"""Proxy the real ABC process in an isolated audit run, retaining its Boolean interfaces."""
import pathlib
import shlex
import shutil
import subprocess
import sys

args=sys.argv[1:]
rc=subprocess.run(["/tmp/morphcore-original-abc",*args]).returncode
if rc==0:
    if "-f" in args:
        script=pathlib.Path(args[args.index("-f")+1])
    else:
        choices=[p for root in (pathlib.Path("/tmp"),pathlib.Path.cwd())
                 for pattern in ("yosys-abc-*/abc.script","_tmp_yosys-abc-*/abc.script") for p in root.glob(pattern)]
        if not choices:
            sys.exit(0)
        script=max(choices,key=lambda p:p.stat().st_mtime_ns)
    files={}
    for line in script.read_text().splitlines():
        tokens=shlex.split(line.strip().rstrip(";"))
        if tokens and tokens[0] in ("read_blif","write_blif","read_library") and len(tokens)==2:
            files[tokens[0]]=pathlib.Path(tokens[1])
    if {"read_blif","write_blif"}<=files.keys():
        root=pathlib.Path("/audit")
        work=root/("abc-%02d"%(len(list(root.glob("abc-[0-9][0-9]")))+1))
        work.mkdir()
        shutil.copyfile(script,work/"abc.script")
        for key,name in (("read_blif","input.blif"),("write_blif","output.blif"),("read_library","generic.genlib")):
            if key in files:
                shutil.copyfile(files[key],work/name)
sys.exit(rc)
