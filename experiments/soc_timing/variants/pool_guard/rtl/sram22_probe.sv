module sram22_probe (
  input wire clk,
  input wire rst_n,
  input wire req_valid,
  input wire req_write,
  input wire [7:0] req_addr,
  input wire [3:0] req_wmask,
  input wire [31:0] req_data,
  output reg rsp_valid,
  output reg [31:0] rsp_data
);
  reg req_valid_q;
  reg req_write_q;
  reg [7:0] req_addr_q;
  reg [3:0] req_wmask_q;
  reg [31:0] req_data_q;
  reg read_pending;
  wire [31:0] sram_dout;
  // Keep the macro's synchronous reset stable around each rising edge.
  reg macro_reset_n;
  always @(negedge clk) macro_reset_n <= rst_n;

  sram22_256x32m4w8 u_mem (
    .clk(clk), .rstb(macro_reset_n), .ce(rst_n && req_valid_q), .we(req_write_q),
    .wmask(req_wmask_q), .addr(req_addr_q), .din(req_data_q), .dout(sram_dout)
  );

  always @(posedge clk) begin
    req_write_q <= req_write;
    req_addr_q <= req_addr;
    req_wmask_q <= req_wmask;
    req_data_q <= req_data;

    if (!rst_n) begin
      req_valid_q <= 1'b0;
      read_pending <= 1'b0;
      rsp_valid <= 1'b0;
    end else begin
      req_valid_q <= req_valid;
      read_pending <= req_valid_q && !req_write_q;
      rsp_valid <= read_pending;
    end

    // rsp_data is meaningful only when rsp_valid is asserted.
    if (read_pending)
      rsp_data <= sram_dout;
  end
endmodule
