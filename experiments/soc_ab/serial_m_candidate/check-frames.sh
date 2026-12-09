#!/usr/bin/env bash
# Reuse the simulator compiled by check-system.sh; run only missing isolated frames.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
hash=$(sha256sum "$here/generated/morphcore_soc.v"|cut -d' ' -f1)
work="$cache/soc-flat-check/$hash"
[[ -x "$work/obj_dir/Vmorphcore_soc" ]]
[[ $(sha256sum "$work/release.v"|cut -d' ' -f1) == "$hash" ]]
[[ $(awk 'NR==1{print $1}' "$here/simulation/converted.sha256") == "$hash" ]]
docker run --rm --network none --cpus=1 --memory=500m --user "$(id -u):$(id -g)" \
  -v "$root/models/mnist/frames:/frames:ro" -v "$work:/build:ro" -v "$here/simulation:/out" \
  morphcore-ibex:3.8.1 bash -ec '
  for f in /frames/*.bin; do
   case_id=$(basename "$f" .bin)
   mkdir -p "/out/$case_id"; cd "/out/$case_id"
   if [[ ! -f sim.log ]] || ! grep -q "PASS=1" sim.log; then
    /build/obj_dir/Vmorphcore_soc infer "$f" >sim.log 2>&1
   fi
   tail -1 sim.log
  done'
python3 -B "$here/compare.py" | tee "$here/simulation/compare.log"
