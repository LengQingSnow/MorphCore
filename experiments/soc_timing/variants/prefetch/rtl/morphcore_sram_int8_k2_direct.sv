module morphcore_sram_int8_k2_core #(
  parameter bit DOUBLE_BUFFER = 1'b0,
  parameter bit SCRATCH_PORT = 1'b0,
  parameter bit RAW_TILE_VALID = 1'b0
) (
  input  wire         clk,
  input  wire         rst_n,
  input  wire         mem_wr_valid,
  output wire         mem_wr_ready,
  input  wire [7:0]   mem_wr_addr,
  input  wire [31:0]  mem_wr_data,
  input  wire [3:0]   mem_wr_mask,
  input  wire         start_valid,
  input  wire         start_bank,
  output wire         start_ready,
  output wire         out_valid,
  input  wire         out_ready,
  output wire [767:0] c_tile,

  input  wire        scratch_req_valid, scratch_req_write,
  input  wire [7:0]  scratch_req_word,
  input  wire [31:0] scratch_req_data,
  input  wire [3:0]  scratch_req_strb,
  output wire        scratch_req_ready,
  output wire        scratch_rsp_valid,
  output wire [31:0] scratch_rsp_data
);
  wire core_start_ready, core_out_valid;
  wire core_start_valid = rst_n && start_valid && !mem_wr_valid;
  wire req_valid, rsp_valid, in_valid, in_ready;
  wire [7:0] req_addr;
  wire [31:0] rsp_data;
  wire [63:0] a_rows, b_cols;
  logic active_bank_q;
  wire [7:0] read_addr = DOUBLE_BUFFER ? {5'b0, active_bank_q, req_addr[1:0]} : req_addr;

  always_ff @(posedge clk) begin
    if (!rst_n)
      active_bank_q <= 1'b0;
    else if (start_valid && start_ready)
      active_bank_q <= start_bank;
  end

  // During a job, feeder reads win the single SRAM port. Writes can use
  // the free edges as long as their address belongs to the inactive bank.
  wire can_stage_next = DOUBLE_BUFFER && mem_wr_addr[2] != active_bank_q && !req_valid;
  assign mem_wr_ready = rst_n && (core_start_ready || can_stage_next);
  assign start_ready = rst_n && core_start_ready && !mem_wr_valid;
  assign out_valid = RAW_TILE_VALID ? core_out_valid : (rst_n && core_out_valid);
  wire write_fire = mem_wr_valid && mem_wr_ready;

  // Auxiliary accesses use addresses 8..255. The array and its feeder
  // have completed the tile before the auxiliary port is allowed to fire.
  // The MMIO address decoder selects exactly one kind of access per cycle.
  assign scratch_req_ready = SCRATCH_PORT && rst_n && core_start_ready;
  wire scratch_fire = scratch_req_ready && scratch_req_valid;
  logic scratch_read_q, scratch_pending_q, scratch_delivered_q;
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      scratch_read_q <= 1'b0;
      scratch_pending_q <= 1'b0;
      scratch_delivered_q <= 1'b0;
    end else begin
      scratch_read_q <= scratch_fire && !scratch_req_write;
      scratch_pending_q <= scratch_read_q;
      scratch_delivered_q <= scratch_pending_q;
    end
  end
  assign scratch_rsp_valid = scratch_delivered_q && rsp_valid;
  assign scratch_rsp_data = rsp_data;

  sram22_probe u_sram (
    .clk(clk), .rst_n(rst_n),
    .req_valid(write_fire || req_valid || scratch_fire),
    .req_write(write_fire || (scratch_fire && scratch_req_write)),
    .req_addr(scratch_fire ? scratch_req_word : write_fire ? mem_wr_addr : read_addr),
    .req_wmask(scratch_fire ? scratch_req_strb : mem_wr_mask),
    .req_data(scratch_fire ? scratch_req_data : mem_wr_data),
    .rsp_valid(rsp_valid), .rsp_data(rsp_data)
  );

  morphcore_sram_feeder u_feeder (
    .clk(clk), .rst_n(rst_n), .start(start_valid && start_ready),
    .req_valid(req_valid), .req_addr(req_addr),
    .rsp_valid(rsp_valid), .rsp_data(rsp_data),
    .in_valid(in_valid), .in_ready(in_ready), .a_rows(a_rows), .b_cols(b_cols)
  );

  wire [575:0] core_tile;
  morphcore_array_4x4 u_core (
    .clk(clk), .rst_n(rst_n),
    .start_valid(core_start_valid), .start_ready(core_start_ready),
    .start_mode(2'b01), .k_elements(7'd2),
    .in_valid(in_valid), .in_ready(in_ready), .a_rows(a_rows), .b_cols(b_cols),
    .out_valid(core_out_valid), .out_ready(out_ready), .c_tile(core_tile)
  );

  // Two signed INT8 products range from -32512 to +32768.
  // Sign-extend 17 result bits to the existing 48-bit-per-lane interface.
  for (genvar lane = 0; lane < 16; lane++) begin : g_result
    assign c_tile[48*lane+:48] = {{31{core_tile[36*lane+16]}}, core_tile[36*lane+:17]};
  end
endmodule

module morphcore_sram_int8_k2 #(
  parameter bit DOUBLE_BUFFER = 1'b0
) (
  input  wire         clk,
  input  wire         rst_n,
  input  wire         mem_wr_valid,
  output wire         mem_wr_ready,
  input  wire [7:0]   mem_wr_addr,
  input  wire [31:0]  mem_wr_data,
  input  wire [3:0]   mem_wr_mask,
  input  wire         start_valid,
  input  wire         start_bank,
  output wire         start_ready,
  output wire         out_valid,
  input  wire         out_ready,
  output wire [767:0] c_tile
);
  morphcore_sram_int8_k2_core #(.DOUBLE_BUFFER(DOUBLE_BUFFER)) u_core (
    .scratch_req_valid(1'b0), .scratch_req_write(1'b0), .scratch_req_word(8'b0),
    .scratch_req_data(32'b0), .scratch_req_strb(4'b0), .scratch_req_ready(),
    .scratch_rsp_valid(), .scratch_rsp_data(), .*
  );
endmodule
