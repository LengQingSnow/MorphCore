#!/usr/bin/env bash
# Mount the tapeout directory at /t (read-only), the jumper directory
# at /work, and select a CORE_DIR containing 6_final.def and 6_final.gds.
set -euo pipefail
cd /work
export HOME=/tmp
export PATH=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin:/OpenROAD-flow-scripts/tools/install/yosys/bin:$PATH
export CORE_DIR="${CORE_DIR:-/t/baseline}"
unset SHELL_ONLY
deck=/t/handoff_20261215/verification/runtime/site/cf_precheck/drc_scripts/sky130A_mr.drc
top=openframe_project_wrapper
for file in "$CORE_DIR/6_final.gds" "$CORE_DIR/6_final.def" "$deck"; do test -s "$file"; done
run_report() {
    local report="$1"
    shift
    echo "Running $report"
    "$@" >"$report" 2>&1 || { tail -45 "$report"; return 1; }
    tail -2 "$report"
}
sha256sum "$CORE_DIR/6_final.gds" "$CORE_DIR/6_final.def" "$deck" \
    /t/integration/{macro.cfg,pin-map.csv,morphcore_soc.lef} \
    /t/handoff_20261215/dv/project_files/verilog/rtl/openframe_project_wrapper.v \
    /t/upstream/openframe_user_project/ip/CF_gpio_config/rtl/CF_gpio_config.v \
    /t/upstream/openframe_user_project/gds/{vccd1_connection,vssd1_connection}.gds \
    /t/handoff_20261215/verification/golden/gds/openframe_project_wrapper_empty.gds > inputs.sha256
run_report elaborate.log yosys -Q -s elaborate.ys
run_report route.log python3 route.py
run_report extract.log openroad -no_init -threads 1 -exit extract.tcl
run_report gl_check.log yosys -Q -s check_gl.ys
run_report antenna_model.log python3 antenna_projection.py
run_report antenna_projection.log openroad -no_init -threads 1 -exit antenna_projection.tcl
run_report joint_model.log python3 antenna_joint.py
run_report antenna_joint.log openroad -no_init -threads 1 -exit antenna_joint.tcl
run_report stream.log klayout -b -r stream.py
run_report shell_drc.log klayout -b -r "$deck" -rd input=/work/shell_only.gds \
    -rd top_cell="$top" -rd report=/work/shell_drc.lyrdb -rd thr=1 \
    -rd feol=true -rd beol=true -rd offgrid=true
run_report normalize_sram.log klayout -b -r normalize_sram.py
run_report verify_gds.log klayout -b -r verify_gds.py
run_report audit.log python3 audit.py
sha256sum "$top".{gds,hier.gds,def,v,lef,odb,spef} morphcore_soc.lef power_access.csv \
    routing.json stream.json sram22_xor.json connectivity.json physical_probes.csv io_rc.csv audit.json \
    shell_drc.lyrdb antenna_pin_areas.json projected_antenna.rpt joint_antenna.rpt antenna_joint.def inputs.sha256 > outputs.sha256
sha256sum -c outputs.sha256
