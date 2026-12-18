// OpenFrame configuration. The files under verilog/includes select one design view.
`ifndef OPENFRAME_IO_PADS
`define OPENFRAME_IO_PADS 44
`endif
`ifdef SIM
`ifndef USE_POWER_PINS
`define USE_POWER_PINS
`endif
`ifndef GL
`ifndef MORPHCORE_CORE_LOGIC_SIM
`define MORPHCORE_CORE_LOGIC_SIM
`endif
`endif
`endif
