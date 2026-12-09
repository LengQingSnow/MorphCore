#!/usr/bin/env bash
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd)
proj=$(cd -- "$p/../.." && pwd)
s=/morphcore/physical/soc_sky130hd
v=${FLOW_VARIANT:-tt_10ns}
[[ "$v" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
case "${1:-soc}" in
  macro) gds=/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.gds; top=sram22_256x32m4w8; label=macro-mpw; e="$p/evidence";;
  soc) gds="$s/artifacts/results/sky130hd/morphcore_soc/$v/6_final.gds"; top=morphcore_soc; label=soc-mpw; e="$p/evidence/$v";;
  control) gds=/evidence/control.gds; top=drc_control; label=control-mpw; e="$p/evidence";;
  *) exit 2;;
esac
mkdir -p "$e"
kc=(docker run --rm --pull=never --network none --cpus=3 --memory=5g -v "$proj:/morphcore:ro" -v "$e:/evidence" -e QT_QPA_PLATFORM=offscreen --entrypoint klayout morphcore-orfs-agent:local -b)
if [[ "$top" == drc_control ]]; then "${kc[@]}" -r "$s/drc-control.py" -rd out=/evidence/control.gds; fi
if [[ "$gds" == /evidence/* ]]; then
  host_gds="$e/${gds#/evidence/}"
else
  host_gds="$proj/${gds#/morphcore/}"
fi
sha256sum "$host_gds" "$p/reference/sky130A_mr.drc" > "$e/$label-inputs.sha256"
"${kc[@]}" -r "$s/reference/sky130A_mr.drc" -rd input="$gds" -rd top_cell="$top" \
   -rd report="/evidence/$label.lyrdb" -rd feol=true -rd beol=true -rd offgrid=true \
   -rd seal=false -rd floating_met=false -rd sram_exclude=false > "$e/$label.log" 2>&1
python3 - "$e/$label.lyrdb" "$top" <<'PY' | tee "$e/$label-summary.json"
from collections import Counter
import json,sys
from xml.etree.ElementTree import parse
r=parse(sys.argv[1])
assert r.findtext("top-cell")==sys.argv[2]
rules=[cat.findtext("name") for cat in r.findall("categories/category")]
assert {"li.1","li.7","li.8"} <= set(rules)
counts=Counter(i.findtext("category").strip("'") for i in r.findall("items/item"))
print(json.dumps({"top":sys.argv[2],"rule_categories":len(rules),"items":sum(counts.values()),"by_rule":dict(counts)},indent=2))
if sys.argv[2]=="drc_control":
    assert counts["li.1"]>0 and counts["li.8"]>0
elif counts:
    sys.exit(1)
PY
