include $(dir $(abspath $(lastword $(MAKEFILE_LIST))))config_subsystem.mk

export DESIGN_NAME = morphcore_npu_subsystem_pingpong
export VERILOG_FILES += $(EXPERIMENT)morphcore_npu_subsystem_pingpong.sv
export PRE_GLOBAL_ROUTE = $(EXPERIMENT)place_pingpong_sram_constants.tcl
