#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
project=$(cd -- "$here/../../.." && pwd)
archive="$project/physical/soc_sky130hd/evidence/e1_round53_80mhz/closure-final-312-20261209"
sky=${SOC_SKY130_PLATFORM:-"$HOME/.local/share/morphcore/orfs_flow/flow/platforms/sky130hd"}
work="$HOME/projects/morphcore-postlayout-312"
mkdir -p "$work"
for ext in odb spef v; do
  gzip -dc "$archive/6_final.$ext.gz" > "$work/6_final.$ext"
done
(
  cd "$work"
  grep -E '  6_final\.(odb|spef|v)$' "$archive/uncompressed.sha256" > inputs.sha256
  cp "$archive/6_final.sdc" .
  sha256sum -c inputs.sha256
  sha256sum 6_final.sdc >> inputs.sha256
)
docker run --rm --pull=never --network none --cpus=2 --memory=5g \
  -v "$work:/out" -v "$here:/scripts:ro" -v "$sky:/sky130:ro" \
  -v "$project/experiments/sram22_1k_finish/macro:/sram:ro" \
  --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad morphcore-orfs-agent:local \
  -no_init -exit -threads 2 /scripts/export-sdf.tcl > "$work/export-sdf.log" 2>&1
cat "$work/export-sdf.log"
sha256sum "$work/6_final.tt.sdf"
