from pathlib import Path
import sys

path = Path("/driver/closure-screen.py")
source, _ = path.read_text(encoding="utf-8").split("branches = sys.argv[1:]", 1)
cut = source.index("                    if n == 5 and branch != ")
end = source.index("                if proc.poll() is not None:", cut)
source = source[:cut] + source[end:]
source = source.replace("/driver/closure-screen-route.tcl", "/driver/closure-repair-route.tcl")
source = source.replace("ROUNDS = (1, 5, 10, 15)", "ROUNDS = (1, 5)")
scope = {}
exec(compile(source, str(path), "exec"), scope)
root = Path("/trial")
scope["publish"](root/"QUEUE-STATUS.json", '{"branch":"E3","stage":"DRT, cap 5, after repaired GRT"}\n')
scope["run"](sys.argv[1])
scope["publish"](root/"QUEUE-STATUS.json", '{"branch":"E2","stage":"preparing floorplan and GRT"}\n')
