include $(dir $(abspath $(lastword $(MAKEFILE_LIST))))config_subsystem_pingpong.mk

export DESIGN_NAME = morphcore_npu_scheduled
export VERILOG_FILES := $(filter-out $(EXPERIMENT)morphcore_npu_subsystem_pingpong.sv,$(VERILOG_FILES)) \
                        $(EXPERIMENT)morphcore_tile_scheduler.sv \
                        $(EXPERIMENT)morphcore_npu_scheduled.sv
export SDC_FILE = $(EXPERIMENT)constraint_scheduled.sdc
