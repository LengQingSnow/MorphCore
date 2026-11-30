export DESIGN_NAME = reconfigurable_pe_multicycle
export PLATFORM = sky130hd
export CORE_UTILIZATION = 40
export VERILOG_FILES = $(PE_RTL)
export SDC_FILE = /job/constraint.sdc
export ABC_CLOCK_PERIOD_IN_PS = $(shell awk '$$1 == "set" && $$2 == "clk_period" { print $$3 * 1000; exit }' "$(SDC_FILE)")
export SYNTH_SCRIPT = /job/synth_opensta_compat.tcl
