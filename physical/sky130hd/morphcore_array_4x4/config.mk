export DESIGN_NAME = morphcore_array_4x4
export PLATFORM = sky130hd
export CORE_UTILIZATION = 40

MORPHCORE_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../../..)

export VERILOG_FILES = \
  $(MORPHCORE_ROOT)/rtl/compute_brick/compute_brick.v \
  $(MORPHCORE_ROOT)/rtl/processing_element/reconfigurable_pe_multicycle.sv \
  $(MORPHCORE_ROOT)/rtl/processing_element/morphcore_mac.sv \
  $(MORPHCORE_ROOT)/rtl/pe_array/morphcore_array.sv \
  $(MORPHCORE_ROOT)/rtl/pe_array/morphcore_array_4x4.sv

export SDC_FILE = $(MORPHCORE_ROOT)/physical/constraints/morphcore_array_4x4/constraint.sdc

# OpenSTA uses nanoseconds here. Yosys passes ABC's -D target in picoseconds.
# Keep the nominal period in the SDC and convert it for this ORFS snapshot.
export ABC_CLOCK_PERIOD_IN_PS ?= $(shell awk '$$1 == "set" && $$2 == "clk_period" { print $$3 * 1000; exit }' "$(SDC_FILE)")

export SYNTH_SCRIPT ?= $(MORPHCORE_ROOT)/physical/sky130hd/morphcore_mac/synth_opensta_compat.tcl
