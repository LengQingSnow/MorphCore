#!/usr/bin/env bash
set -euo pipefail
variant=serial_m_rim_north_eco_10ns
soc=/morphcore/physical/soc_sky130hd
base="$soc/artifacts/results/sky130hd/morphcore_soc/serial_m_rim_north_10ns"
tools=/OpenROAD-flow-scripts/tools/install
openroad="$tools/OpenROAD/bin/openroad"
if [[ "$*" == E2 && -d /trial/E3-cts-pass-grt-failed ]]; then
  for ((attempt=0; attempt<360; attempt++)); do
    if [[ -f /trial/E3/grt.exit ]]; then break; fi
    sleep 10
  done
  if [[ -f /trial/E3/grt.exit ]]; then
    python3 -B /driver/closure-repair-one.py E3
  else
    printf 'E3 retry did not publish its exit receipt; preserving the first GRT failure.\n' >&2
  fi
fi
for branch in "$@"; do
  b="/trial/$branch"
  mkdir -p "$b"
  gp=0; dp=0; addon=0.20
  checkpoint=()
  case "$branch" in
    E3) gp=1; dp=1; checkpoint=(3_place.odb 3_place.sdc); source="/prior/E3/work/results/sky130hd/morphcore_soc/$variant" ;;
    E3G) gp=1; checkpoint=(4_1_cts.odb 4_cts.sdc); source="/prior/E3G/work/results/sky130hd/morphcore_soc/$variant" ;;
    E2) addon=0.10; checkpoint=(2_floorplan.odb 2_floorplan.sdc); source="$base" ;;
    E4) gp=2; dp=2; checkpoint=(2_floorplan.odb 2_floorplan.sdc); source="$base" ;;
    E5) gp=1; dp=1; addon=0.10; checkpoint=(2_floorplan.odb 2_floorplan.sdc); source="$base" ;;
    E6|E8) checkpoint=(5_1_grt.odb 4_cts.sdc); source="/prior/E0/work/results/sky130hd/morphcore_soc/$variant" ;;
    E7) checkpoint=(2_floorplan.odb 2_floorplan.sdc); source="$base" ;;
    *) exit 2 ;;
  esac
  stage="$b/work/results/sky130hd/morphcore_soc/$variant"
  if [[ "$branch" == E3 ]] && [[ -s "/trial/E3-cts-pass-grt-failed/work/results/sky130hd/morphcore_soc/$variant/4_1_cts.odb" ]]; then
    source="/trial/E3-cts-pass-grt-failed/work/results/sky130hd/morphcore_soc/$variant"
    checkpoint=(4_1_cts.odb 4_cts.sdc)
  fi
  mkdir -p "$stage" "$b/work/logs/sky130hd/morphcore_soc/$variant"
  logpath="$b/work/logs/sky130hd/morphcore_soc/$variant"
  locks=()
  for name in "${checkpoint[@]}"; do
    cp -p "$source/$name" "$stage/$name"
    sha256sum "$source/$name" >> "$b/input-sha256.txt"
    locks+=(-o "$stage/$name")
  done
  if [[ "$branch" == E3 || "$branch" == E3G ]]; then
    cp -p "/prior/$branch/work/logs/sky130hd/morphcore_soc/$variant/3_3_place_gp.log" "$logpath/"
  fi
  printf 'branch=%s addon=%s global_pad=%s detail_pad=%s\n' "$branch" "$addon" "$gp" "$dp" | tee "$b/config.txt"
  date -Iseconds > "$b/grt.start"
  rc=0
  if [[ "$branch" == E7 ]]; then
    cp -p "$stage/2_floorplan.odb" "$b/north-original.odb"
    CLOSURE_BRANCH="$b" "$openroad" -no_init -threads 3 -exit /driver/closure-north-e7.tcl > "$b/north-edit.log" 2>&1 || rc=$?
  fi
  if [[ "$rc" == 0 ]]; then
    case "$branch" in
      E8) printf 'Reused E0 global-route checkpoint for the search-order comparison.\n' > "$b/grt.log" ;;
      E6) CLOSURE_BRANCH="$b" "$openroad" -no_init -threads 3 -exit /driver/closure-capacity-e6.tcl > "$b/grt.log" 2>&1 || rc=$? ;;
      *) north=()
         if [[ "$branch" == E7 ]]; then north=(CLOSURE_NORTH_GAPS_REMOVED=1); fi
         env "${north[@]}" make "${locks[@]}" \
          FLOW_HOME=/orfs-flow/flow WORK_HOME="$b/work" DESIGN_CONFIG="$soc/config.mk" \
          VERILOG_FILES=/morphcore/experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v \
          FLOW_VARIANT="$variant" NUM_CORES=3 \
          PLACE_DENSITY_LB_ADDON="$addon" CELL_PAD_IN_SITES_GLOBAL_PLACEMENT="$gp" CELL_PAD_IN_SITES_DETAIL_PLACEMENT="$dp" \
          "OPENROAD_EXE=$openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" KLAYOUT_CMD=/usr/bin/klayout grt \
          > "$b/grt.log" 2>&1 || rc=$? ;;
    esac
  fi
  if [[ "$rc" == 0 && ! -s "$stage/5_1_grt.odb" ]]; then rc=3; fi
  echo "$rc" > "$b/grt.exit"
  date -Iseconds > "$b/grt.end"
  printf 'GRT %s rc=%s\n' "$branch" "$rc"
done
