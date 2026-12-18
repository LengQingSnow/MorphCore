#!/usr/bin/env bash
set -eu
source_dir=/job/scratch/klvs/$1
(cd "$source_dir"; sha256sum -c derived.sha256)
klayout -b -r "/job/klvs/recipe/$2.py" -rd "result=$source_dir/derived.l2n.gz"
