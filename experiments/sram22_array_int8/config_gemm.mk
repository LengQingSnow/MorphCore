include $(dir $(abspath $(lastword $(MAKEFILE_LIST))))config_subsystem.mk

export DESIGN_NAME = morphcore_npu_gemm
export VERILOG_FILES := $(filter-out $(EXPERIMENT)morphcore_npu_subsystem.sv,$(VERILOG_FILES)) \
                        $(EXPERIMENT)morphcore_gemm_scheduler.sv \
                        $(EXPERIMENT)morphcore_npu_gemm.sv
export SDC_FILE = $(EXPERIMENT)constraint_gemm.sdc
export PRE_GLOBAL_ROUTE = $(EXPERIMENT)place_pingpong_sram_constants.tcl
