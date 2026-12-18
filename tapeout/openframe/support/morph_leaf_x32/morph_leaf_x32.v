// Non-inverting leaf with one predriver and a parallel final stage.
// A is the only logical input. See cell LVS and extracted SPICE.
`timescale 1ns/1ps
`celldefine
module morph_leaf_x32 (
  output wire X,
  input wire A
`ifdef USE_POWER_PINS
  ,inout wire VGND, VNB, VPB, VPWR
`endif
);
  wire pre, driven;
  not (pre,A);
  not (driven,pre);
`ifdef USE_POWER_PINS
  assign X = (VGND===1'b0 && VNB===1'b0 && VPB===1'b1 && VPWR===1'b1) ? driven : 1'bx;
`else
  assign X = driven;
`endif
  specify
     (A => X) = (0,0);
  endspecify
endmodule
`endcelldefine
