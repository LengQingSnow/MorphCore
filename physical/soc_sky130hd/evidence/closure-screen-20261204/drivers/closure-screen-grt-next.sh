#!/usr/bin/env bash
set -euo pipefail
variant=serial_m_rim_north_eco_10ns
soc=/morphcore/physical/soc_sky130hd
base="$soc/artifacts/results/sky130hd/morphcore_soc/serial_m_rim_north_10ns"
tools=/OpenROAD-flow-scripts/tools/install
sha256sum "$base/2_floorplan.odb" "$base/2_floorplan.sdc" \
  /morphcore/experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v \
  "$soc/constraint.sdc" "$soc/config.mk" "$soc/agent-seed.mk" \
  /orfs-flow/flow/scripts/util.tcl > /trial/input-sha256.txt
for branch in "$@"; do
  b="/trial/$branch"
  mkdir -p "$b"
  gp=0; dp=0; addon=0.20
  case "$branch" in E2) addon=0.10 ;; E5) addon=0.10; gp=1; dp=1 ;; E3G) gp=1 ;; *) exit 2 ;; esac
  stage="$b/work/results/sky130hd/morphcore_soc/$variant"
  mkdir -p "$stage"
  cp -p "$base/2_floorplan.odb" "$base/2_floorplan.sdc" "$stage/"
  date -Iseconds > "$b/grt.start"
  printf 'branch=%s addon=%s global_pad=%s detail_pad=%s\n' "$branch" "$addon" "$gp" "$dp" | tee "$b/config.txt"
  rc=0
  make -o "$stage/2_floorplan.odb" -o "$stage/2_floorplan.sdc" \
    FLOW_HOME=/orfs-flow/flow WORK_HOME="$b/work" DESIGN_CONFIG="$soc/config.mk" \
    VERILOG_FILES=/morphcore/experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v \
    FLOW_VARIANT="$variant" NUM_CORES=3 \
    PLACE_DENSITY_LB_ADDON="$addon" CELL_PAD_IN_SITES_GLOBAL_PLACEMENT="$gp" CELL_PAD_IN_SITES_DETAIL_PLACEMENT="$dp" \
    "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" KLAYOUT_CMD=/usr/bin/klayout grt \
    > "$b/grt.log" 2>&1 || rc=$?
  printf '%d\n' "$rc" > "$b/grt.exit"
  date -Iseconds > "$b/grt.end"
  printf 'GRT %s rc=%s\n' "$branch" "$rc"
done
