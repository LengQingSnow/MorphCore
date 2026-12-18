#!/usr/bin/env bash
set -euo pipefail
r=/job/klvs/recipe
root=/job/scratch/klvs
klayout -b -r "$r/native.py" -rd project=/job/package -rd hdlib=/job/package/independent_lvs/reference/sky130_fd_sc_hd.spice -rd decoded="$root/$1" -rd masks="$root/$2"
