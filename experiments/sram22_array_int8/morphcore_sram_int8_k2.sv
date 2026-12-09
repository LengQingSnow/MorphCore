module morphcore_sram_int8_k2 (
  input  wire         clk,
  input  wire         rst_n,
  input  wire         mem_wr_valid,
  output wire         mem_wr_ready,
  input  wire [7:0]   mem_wr_addr,
  input  wire [31:0]  mem_wr_data,
  input  wire [3:0]   mem_wr_mask,
  input  wire         start_valid,
  output wire         start_ready,
  output wire         out_valid,
  input  wire         out_ready,
  output wire [767:0] c_tile
);
  wire core_start_ready, core_out_valid;
  wire core_start_valid = rst_n && start_valid && !mem_wr_valid;
  wire req_valid, rsp_valid, in_valid, in_ready;
  wire [7:0] req_addr;
  wire [31:0] rsp_data;
  wire [63:0] a_rows, b_cols;

  // The accumulator does not return to IDLE until the tile is accepted.
  assign mem_wr_ready = rst_n && core_start_ready;
  assign start_ready = mem_wr_ready && !mem_wr_valid;
  assign out_valid = rst_n && core_out_valid;
  wire write_fire = mem_wr_valid && mem_wr_ready;

  sram22_probe u_sram (
    .clk(clk), .rst_n(rst_n),
    .req_valid(write_fire || req_valid), .req_write(write_fire),
    .req_addr(write_fire ? mem_wr_addr : req_addr),
    .req_wmask(mem_wr_mask), .req_data(mem_wr_data),
    .rsp_valid(rsp_valid), .rsp_data(rsp_data)
  );

  morphcore_sram_feeder u_feeder (
    .clk(clk), .rst_n(rst_n), .start(start_valid && start_ready),
    .req_valid(req_valid), .req_addr(req_addr),
    .rsp_valid(rsp_valid), .rsp_data(rsp_data),
    .in_valid(in_valid), .in_ready(in_ready), .a_rows(a_rows), .b_cols(b_cols)
  );

  morphcore_k_accumulator u_core (
    .clk(clk), .rst_n(rst_n),
    .start_valid(core_start_valid), .start_ready(core_start_ready),
    .start_mode(2'b01), .k_total(10'd2), .bias_tile(512'b0),
    .in_valid(in_valid), .in_ready(in_ready), .a_rows(a_rows), .b_cols(b_cols),
    .out_valid(core_out_valid), .out_ready(out_ready), .c_tile(c_tile)
  );
endmodule
