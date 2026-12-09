PHYSICAL_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
PROJECT_DIR := $(abspath $(PHYSICAL_DIR)/../..)
SRAM_MASTER := sram22_256x32m4w8
SRAM := $(PROJECT_DIR)/experiments/sram22_1k_finish/macro/$(SRAM_MASTER)
export PLATFORM = sky130hd
export DESIGN_NAME = morphcore_soc
export VERILOG_FILES = $(PROJECT_DIR)/experiments/soc_system/generated/morphcore_soc.v
export SDC_FILE = $(PHYSICAL_DIR)constraint.sdc
export ADDITIONAL_LEFS = $(SRAM).lef
export ADDITIONAL_LIBS = $(SRAM)_tt_025C_1v80.lib
export ADDITIONAL_GDS = $(SRAM).gds
export DIE_AREA = 0 0 1720 1920
export CORE_AREA = 10 10 1710 1910
export MACRO_PLACE_HALO = 6 6
export MACRO_PLACE_CHANNEL = 12 12
export MACRO_PLACEMENT_TCL = $(PHYSICAL_DIR)place_macros.tcl
export PDN_TCL = $(PHYSICAL_DIR)pdn.tcl
# Uses the same artifact-backed macro rail geometry as the integrated NPU.
export FASTROUTE_TCL = $(PROJECT_DIR)/experiments/rtl_agent/k_accumulator_48/fastroute.tcl
# Older bundled OpenROAD fails in global-route antenna marker creation on this SRAM.
# The detailed-route antenna repair, final check, and raw GDS DRC are independent.
export SKIP_ANTENNA_REPAIR = 1
include $(PHYSICAL_DIR)agent-seed.mk

# The embedded 2048 x 32 firmware ROM is read-only; all 13 writable SRAMs remain hard macros.
export SYNTH_MEMORY_MAX_BITS = 65536

# Export the delivered core supply terminals on two existing met5 straps.
export PRE_GLOBAL_ROUTE = $(PHYSICAL_DIR)add_pg_ports.tcl

# Isolate the timing effect of mapping Yosys $fa/$ha to fixed SKY130 hard adders.
ifneq (,$(filter prefetch_rim_abc_10ns serial_m_rim_10ns serial_m_rim_north_10ns serial_m_rim_north_eco_10ns,$(FLOW_VARIANT)))
export ADDER_MAP_FILE :=
endif

# The sampled blockage has local met2/met4 overflow despite ~39% global demand.
# Use legal uncovered capacity, retaining the exact LEF and detailed-route rules.
ifneq (,$(findstring _rim_,$(FLOW_VARIANT)))
export FASTROUTE_TCL = $(PHYSICAL_DIR)fastroute-rim.tcl
export GLOBAL_ROUTE_ARGS = -congestion_iterations 120 -congestion_report_iter_step 20 -verbose
endif

# Keep the verified CTS topology and buffer each 222 fF SRAM clock leaf locally.
ifneq (,$(filter serial_m_rim_north_10ns serial_m_rim_north_eco_10ns,$(FLOW_VARIANT)))
export CTS_ARGS = -sink_clustering_enable -balance_levels -sink_clustering_size 20 -sink_clustering_max_diameter 100
export SETUP_SLACK_MARGIN = 0.08
export HOLD_SLACK_MARGIN = 0.04
endif

ifeq ($(FLOW_VARIANT),serial_m_rim_north_eco_10ns)
export PRE_GLOBAL_ROUTE = $(PHYSICAL_DIR)macro-data-eco.tcl
endif
