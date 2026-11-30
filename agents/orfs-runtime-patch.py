from pathlib import Path

runtime = Path("/home/openroad/.local/share/morphcore")


def replace_once(file, old, new):
    source = file.read_text()
    if source.count(new) == 1:
        return
    if source.count(old) != 1:
        raise ValueError(f"Unexpected content in {file}")
    file.write_text(source.replace(old, new, 1))


replace_once(
    runtime / "orfs_flow/flow/scripts/write_ref_sdc.tcl",
    "$env(RESULTS_DIR)",
    "$::env(RESULTS_DIR)",
)
replace_once(
    runtime / "orfs_flow/flow/scripts/detail_route.tcl",
    "if {[expr [file exists $::env(REPORTS_DIR)/congestion.rpt] && \\\n"
    "    [file size $::env(REPORTS_DIR)/congestion.rpt] != 0]} {",
    "if {[file exists $::env(REPORTS_DIR)/congestion.rpt] &&\n"
    "    [file size $::env(REPORTS_DIR)/congestion.rpt] != 0} {",
)
detail_route = runtime / "orfs_flow/flow/scripts/detail_route.tcl"
replace_once(
    detail_route,
    "append_env_var additional_args MIN_ROUTING_LAYER -bottom_routing_layer 1\n"
    "append_env_var additional_args MAX_ROUTING_LAYER -top_routing_layer 1\n",
    "# Signal layers are configured before detailed_route.\n",
)
replace_once(
    detail_route,
    "log_cmd detailed_route {*}$all_args\n\n"
    "set_global_routing_layer_adjustment $env(MIN_ROUTING_LAYER)-$env(MAX_ROUTING_LAYER) 0.5\n"
    "set_routing_layers -signal $env(MIN_ROUTING_LAYER)-$env(MAX_ROUTING_LAYER)\n",
    "set_routing_layers -signal $::env(MIN_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER)\n"
    "log_cmd detailed_route {*}$all_args\n\n"
    "set_global_routing_layer_adjustment $env(MIN_ROUTING_LAYER)-$env(MAX_ROUTING_LAYER) 0.5\n",
)
replace_once(
    runtime / "orfs_flow/flow/scripts/final_report.tcl",
    "if {[expr [llength [info procs save_image]] > 0]} {",
    "if {[info exists ::env(MORPHCORE_ORFS_SAVE_IMAGES)] &&"
    " $::env(MORPHCORE_ORFS_SAVE_IMAGES) && [llength [info procs save_image]] > 0} {",
)

driver = runtime / "orfs_agent/maindriver.sh"
replace_once(driver, "PARALLEL_RUNS=50\n", "PARALLEL_RUNS=1\n")
replace_once(driver, "TOTAL_CPUS=110\n", "TOTAL_CPUS=${TOTAL_CPUS:-4}\n")
replace_once(driver, "TOTAL_RAM=220\n", "TOTAL_RAM=${TOTAL_RAM:-6}\n")
