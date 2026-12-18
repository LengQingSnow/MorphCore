// Signal-only sv2v RTL lacks the physical macro's VDD/VSS ports.
`ifdef SIM
`ifndef GL
`ifndef MORPHCORE_CORE_LOGIC_SIM
`define MORPHCORE_CORE_LOGIC_SIM
`endif
`endif
`endif
