PROBE_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
SRAM22 := $(PROBE_DIR)macro/sram22_256x32m4w8

export PLATFORM = sky130hd
export DESIGN_NAME = sram22_probe
export VERILOG_FILES = $(PROBE_DIR)sram22_probe.sv
export SDC_FILE = $(PROBE_DIR)constraint.sdc

export ADDITIONAL_LEFS = $(SRAM22).lef
export ADDITIONAL_LIBS = $(SRAM22)_tt_025C_1v80.lib
export ADDITIONAL_GDS = $(SRAM22).gds

export DIE_AREA = 0 0 390 520
export CORE_AREA = 10 10 380 510
export MACRO_PLACEMENT_TCL = $(PROBE_DIR)place_macro.tcl
export PDN_TCL = $(PROBE_DIR)pdn.tcl
export MACRO_PLACE_HALO = 5 5
export MACRO_PLACE_CHANNEL = 10 10
export PLACE_DENSITY = 0.35
export PRE_GLOBAL_ROUTE = $(PROBE_DIR)place_reset_buffer.tcl
