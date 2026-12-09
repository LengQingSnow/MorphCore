#!/usr/bin/env bash
set -euo pipefail
work=/overnight
soc=/morphcore/physical/soc_sky130hd
variant=serial_m_rim_north_eco_10ns
base="$soc/artifacts/results/sky130hd/morphcore_soc/serial_m_rim_north_10ns"
rtl=/morphcore/experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v
tools=/OpenROAD-flow-scripts/tools/install
openroad="$tools/OpenROAD/bin/openroad"
stage="$work/work/results/sky130hd/morphcore_soc/$variant"
mkdir -p "$stage" "$work/native" "$work/extension"
cp -p "$base/2_floorplan.odb" "$base/2_floorplan.sdc" "$stage/"
sha256sum "$base/2_floorplan.odb" "$base/2_floorplan.sdc" "$rtl" "$soc/constraint.sdc" "$soc/config.mk" > "$work/inputs.sha256"
printf 'target_density=0.5425\nlb_addon=0.15\nnative_limit=64\ncumulative_limit=110\n' > "$work/parameters.txt"
echo grt > "$work/stage.txt"
if ! make -o "$stage/2_floorplan.odb" -o "$stage/2_floorplan.sdc" \
    FLOW_HOME=/orfs-flow/flow WORK_HOME="$work/work" DESIGN_CONFIG="$soc/config.mk" \
    VERILOG_FILES="$rtl" FLOW_VARIANT="$variant" NUM_CORES=3 \
    PLACE_DENSITY_LB_ADDON=0.15 CELL_PAD_IN_SITES_GLOBAL_PLACEMENT=0 CELL_PAD_IN_SITES_DETAIL_PLACEMENT=0 \
    "OPENROAD_EXE=$openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" KLAYOUT_CMD=/usr/bin/klayout grt \
    > "$work/grt.log" 2>&1; then
  echo grt_failed > "$work/stage.txt"
  exec sleep infinity
fi
test -s "$stage/5_1_grt.odb"
gp="$work/work/logs/sky130hd/morphcore_soc/$variant/3_3_place_gp.log"
if ! grep -q 'Placement target density: *0\.5425' "$gp"; then
  echo density_verification_failed > "$work/stage.txt"
  exec sleep infinity
fi
sha256sum "$stage/5_1_grt.odb" "$stage/4_cts.sdc" > "$work/grt-checkpoint.sha256"
echo drt_preparation > "$work/stage.txt"
export E1_OVERNIGHT_SDC="$stage/4_cts.sdc"
exec python3 -B -u /overnight/drivers/e1-overnight-route.py
