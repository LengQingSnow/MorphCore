#!/usr/bin/env bash
set -euo pipefail
d=/job/scratch/klvs/$1
(cd "$d"; sha256sum -c derived.sha256)
klayout -b -r /job/klvs/recipe/probes.py -rd "project=/job/package" -rd "result=$d/derived.l2n.gz"
