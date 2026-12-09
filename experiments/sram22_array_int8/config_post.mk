include $(dir $(abspath $(lastword $(MAKEFILE_LIST))))config_gemm.mk

export DESIGN_NAME = morphcore_npu_post
export VERILOG_FILES += $(EXPERIMENT)morphcore_requant.sv \
                        $(EXPERIMENT)morphcore_argmax.sv \
                        $(EXPERIMENT)morphcore_npu_post.sv
export SDC_FILE = $(EXPERIMENT)constraint_post.sdc
export PRE_GLOBAL_ROUTE = $(EXPERIMENT)place_sram_reset.tcl
