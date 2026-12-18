#!/usr/bin/env bash
set -euo pipefail
r=/job/klvs/recipe
d=/job/scratch/klvs
if [[ "$1" = control ]];then
  klayout -b -r "$r/native_chip.py"
else
  klayout -b -r "$r/native_chip.py" -rd project=/job/package -rd intent="$d/$1" -rd decoded="$d/$2" -rd masks="$d/$3" -rd probe_dir="$d/$4"
fi
