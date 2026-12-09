module morphcore_sram_mmio #(
  parameter bit DOUBLE_BUFFER = 1'b0,
  parameter bit SCRATCH_PORT = 1'b0
) (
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
  output logic [31:0] rsp_rdata,
  output logic       rsp_error
);
  // Byte offsets from the NPU base address.
  // 0x00..0x0c: write A[:,0], B[0,:], A[:,1], B[1,:].
  // 0x10: write START in bit 0 (byte lane 0). Bit 1 selects the bank.
  // 0x20..0x2c: operand words for bank 1 when double buffering is enabled.
  // 0x14: read STATUS, bit 0 BUSY and bit 1 DONE.
  // 0x40..0x7c: read the 16 signed result words in row-major order.
  localparam logic [31:0] CONTROL = 32'h10;
  localparam logic [31:0] STATUS = 32'h14;
  localparam logic [31:0] RESULT_FIRST = 32'h40;
  localparam logic [31:0] RESULT_LAST = 32'h7c;

  logic rsp_pending_q, busy_q, done_q, busy_bank_q;
  logic [511:0] result_q;
  wire mem_wr_ready, start_ready, tile_valid;
  wire [767:0] tile;

  logic scratch_wait_q;
  wire scratch_ready, scratch_read_valid;
  wire [31:0] scratch_read_data;
  // The scratch page is addressed by bytes on the MMIO bus.
  wire scratch_access = SCRATCH_PORT && req_addr[31:10] == 22'd1 && req_addr[9:5] != 0 &&
                        req_addr[1:0] == 2'b00;
  wire [7:0] scratch_word = req_addr[9:2];

  // The inactive bank can wait a cycle for a feeder read to use the SRAM.
  assign req_ready = rst_n && !rsp_pending_q && !scratch_wait_q &&
                     (!req_valid || !scratch_access || scratch_ready) &&
                     (!DOUBLE_BUFFER || !req_valid || !req_write ||
                      !operand_writable || mem_wr_ready);
  assign rsp_valid = rst_n && rsp_pending_q;
  wire request_fire = req_valid && req_ready;
  wire aligned = req_addr[1:0] == 2'b00;
  wire operand_bank1 = DOUBLE_BUFFER && req_addr[31:4] == 28'h2;
  wire operand_address = req_addr <= 32'h0c || operand_bank1;
  wire operand_writable = aligned && operand_address &&
                          (!busy_q || (DOUBLE_BUFFER && operand_bank1 != busy_bank_q));
  wire result_address = req_addr >= RESULT_FIRST && req_addr <= RESULT_LAST;
  wire start_requested = req_wdata[0] && req_wstrb[0];
  wire operand_write = request_fire && req_write && operand_writable;
  wire start_bank = DOUBLE_BUFFER && req_wdata[1];
  wire start = request_fire && req_write && req_addr == CONTROL &&
               start_requested && !busy_q;
  wire tile_ready = rst_n && busy_q;

  morphcore_sram_int8_k2_core #(.DOUBLE_BUFFER(DOUBLE_BUFFER), .SCRATCH_PORT(SCRATCH_PORT), .RAW_TILE_VALID(1'b1)) u_npu (
    .clk(clk), .rst_n(rst_n),
    .mem_wr_valid(operand_write), .mem_wr_ready(mem_wr_ready),
    .mem_wr_addr({5'b0, operand_bank1, req_addr[3:2]}), .mem_wr_data(req_wdata), .mem_wr_mask(req_wstrb),
    .start_valid(start), .start_ready(start_ready), .start_bank(start_bank),
    .out_valid(tile_valid), .out_ready(tile_ready), .c_tile(tile),
    .scratch_req_valid(request_fire && scratch_access), .scratch_req_ready(scratch_ready),
    .scratch_req_write(req_write), .scratch_req_word(scratch_word),
    .scratch_req_data(req_wdata), .scratch_req_strb(req_wstrb),
    .scratch_rsp_valid(scratch_read_valid), .scratch_rsp_data(scratch_read_data)
  );

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      rsp_pending_q <= 1'b0;
      scratch_wait_q <= 1'b0;
      rsp_rdata <= 32'b0;
      rsp_error <= 1'b0;
      busy_q <= 1'b0;
      busy_bank_q <= 1'b0;
      done_q <= 1'b0;
    end else begin
      if (rsp_valid && rsp_ready)
        rsp_pending_q <= 1'b0;

      if (request_fire) begin
        rsp_pending_q <= 1'b1;
        rsp_rdata <= 32'b0;
        rsp_error <= 1'b0;

        if (scratch_access) begin
          if (!req_write) begin
            rsp_pending_q <= 1'b0;
            scratch_wait_q <= 1'b1;
          end
        end else if (!aligned)
          rsp_error <= 1'b1;
        else if (req_write) begin
          if (operand_address)
            rsp_error <= !operand_writable || !mem_wr_ready;
          else if (req_addr == CONTROL)
            rsp_error <= start_requested && (busy_q || !start_ready);
          else
            rsp_error <= 1'b1;
        end else if (req_addr == STATUS)
          rsp_rdata <= {30'b0, done_q, busy_q};
        else if (result_address && done_q)
          rsp_rdata <= result_q[32*req_addr[5:2]+:32];
        else
          rsp_error <= 1'b1;
      end

      if (scratch_wait_q && scratch_read_valid) begin
        scratch_wait_q <= 1'b0;
        rsp_pending_q <= 1'b1;
        rsp_rdata <= scratch_read_data;
      end

      if (start && start_ready) begin
        busy_q <= 1'b1;
        busy_bank_q <= start_bank;
        done_q <= 1'b0;
      end
      if (tile_valid && tile_ready) begin
        busy_q <= 1'b0;
        done_q <= 1'b1;
      end
    end
  end

  // The fixed INT8 K=2 result is already sign-extended in every tile lane.
  // The low 32 bits retain its full value. DONE gates reads after reset.
  for (genvar lane = 0; lane < 16; lane++) begin : g_result
    always_ff @(posedge clk) begin
      // Both enables are registered. A payload captured at reset is hidden by DONE.
      if (tile_valid && busy_q)
        result_q[32*lane+:32] <= tile[48*lane+:32];
    end
  end
endmodule
