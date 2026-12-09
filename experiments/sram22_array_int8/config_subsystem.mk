include $(dir $(abspath $(lastword $(MAKEFILE_LIST))))config_fixed_k2.mk

export DESIGN_NAME = morphcore_npu_subsystem
export VERILOG_FILES += $(EXPERIMENT)morphcore_sram_mmio.sv \
                        $(EXPERIMENT)morphcore_dma.sv \
                        $(EXPERIMENT)morphcore_npu_subsystem.sv
export SDC_FILE = $(EXPERIMENT)constraint_subsystem.sdc
