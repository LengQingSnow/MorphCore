include $(dir $(abspath $(lastword $(MAKEFILE_LIST))))config.mk

export VERILOG_FILES := $(filter-out $(PROJECT)/rtl/npu/morphcore_k_accumulator.sv $(EXPERIMENT)morphcore_sram_int8_k2.sv,$(VERILOG_FILES)) $(EXPERIMENT)morphcore_sram_int8_k2_direct.sv
export DIE_AREA = 0 0 1120 1040
export CORE_AREA = 10 10 1110 1030
export PLACE_DENSITY = 0.32
