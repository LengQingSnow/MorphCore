#!/usr/bin/env bash
set -euo pipefail
r=/job/klvs/recipe
src=/job/scratch/klvs/$1
g=/job/package/gds/openframe_project_wrapper.gds
if [[ "${2:-}" = trial ]];then g=/job/scratch/klvs/leaftrial/test.gds;fi
(cd "$src";sha256sum -c derived.sha256)
klayout -b -r "$r/masks.py" -rd result="$src/derived.l2n.gz" -rd gds="$g"
