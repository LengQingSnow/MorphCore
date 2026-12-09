// Physical top for the two-bank implementation. Keep the host bus unchanged.
module morphcore_npu_subsystem_pingpong (
  input  wire        clk,
  input  wire        rst_n,
  input  wire        req_valid,
  output wire        req_ready,
  input  wire        req_write,
  input  wire [31:0] req_addr,
  input  wire [31:0] req_wdata,
  input  wire [3:0]  req_wstrb,
  output wire        rsp_valid,
  input  wire        rsp_ready,
  output wire [31:0] rsp_rdata,
  output wire        rsp_error
);
  morphcore_npu_subsystem #(.DOUBLE_BUFFER(1'b1)) u_subsystem (.*);
endmodule
