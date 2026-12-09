EXPERIMENT := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
PROJECT := $(abspath $(EXPERIMENT)/../..)
SRAM_PROBE := $(PROJECT)/experiments/sram22_1k_finish
SRAM := $(SRAM_PROBE)/macro/sram22_256x32m4w8

export PLATFORM = sky130hd
export DESIGN_NAME = morphcore_sram_int8_k2
export VERILOG_FILES = $(PROJECT)/experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv \
                       $(PROJECT)/rtl/processing_element/morphcore_mac.sv \
                       $(PROJECT)/rtl/pe_array/morphcore_array.sv \
                       $(PROJECT)/rtl/pe_array/morphcore_array_4x4.sv \
                       $(PROJECT)/rtl/npu/morphcore_k_accumulator.sv \
                       $(SRAM_PROBE)/sram22_probe.sv \
                       $(EXPERIMENT)morphcore_sram_feeder.sv \
                       $(EXPERIMENT)morphcore_sram_int8_k2.sv
export SDC_FILE = $(EXPERIMENT)constraint.sdc

export ADDITIONAL_LEFS = $(SRAM).lef
export ADDITIONAL_LIBS = $(SRAM)_tt_025C_1v80.lib
export ADDITIONAL_GDS = $(SRAM).gds

export DIE_AREA = 0 0 940 880
export CORE_AREA = 10 10 930 870
export MACRO_PLACE_HALO = 6 6
export MACRO_PLACE_CHANNEL = 12 12
export PLACE_DENSITY = 0.60
export MACRO_PLACEMENT_TCL = $(EXPERIMENT)place_macro.tcl
export PDN_TCL = $(EXPERIMENT)pdn.tcl
export FASTROUTE_TCL = $(PROJECT)/experiments/rtl_agent/k_accumulator_48/fastroute.tcl
export PRE_GLOBAL_ROUTE = $(EXPERIMENT)place_sram_reset.tcl

# Keep the post-detail-route antenna repair and final antenna check enabled.
# The pinned router failed while writing markers during global antenna repair.
export SKIP_ANTENNA_REPAIR = 1
