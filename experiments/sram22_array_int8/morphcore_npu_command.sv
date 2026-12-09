// 32-bit, one-outstanding MMIO command port for the MorphCore NPU.
module morphcore_npu_command (
  input  wire        clk, rst_n,
  input  wire        req_valid, req_write,
  input  wire [31:0] req_addr, req_wdata,
  input  wire [3:0]  req_wstrb,
  output wire        req_ready,
  output wire        rsp_valid,
  input  wire        rsp_ready,
  output wire        rsp_error,
  output wire [31:0] rsp_rdata,

  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready
);
  // Keep the legacy port list so existing wildcard testbenches remain source-compatible.
  morphcore_npu_command_observed u_command(
    .busy_o(), .retire_ok_o(), .retire_err_o(), .gemm_o(), .m_o(), .n_o(), .k_o(), .*
  );
endmodule

// 32-bit, one-outstanding MMIO command port for the MorphCore NPU.
module morphcore_npu_command_observed (
  input  wire        clk, rst_n,
  input  wire        req_valid, req_write,
  input  wire [31:0] req_addr, req_wdata,
  input  wire [3:0]  req_wstrb,
  output wire        req_ready,
  output wire        rsp_valid,
  input  wire        rsp_ready,
  output logic       rsp_error,
  output logic [31:0] rsp_rdata,

  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready,
  output wire        busy_o, retire_ok_o, retire_err_o, gemm_o,
  output wire [10:0] m_o, n_o,
  output wire [9:0]  k_o
);
  localparam [31:0] CONTROL = 32'h000, STATUS = 32'h004, MODE = 32'h008, QUANT = 32'h024,
    RESULT_DIMS = 32'h028, CLASS = 32'h02c, OUTPUT_OFFSET = 32'h030, BIAS_TOP_OFFSET = 32'h034,
    OUTPUT_FIRST = 32'h420, BIAS_TOP = 32'h7fc;
  typedef enum logic [1:0] {IDLE, ISSUE, ACTIVE} command_state_t;
  command_state_t command_q;
  logic [255:0] config_q;
  wire [31:0] mode = config_q[0+:32];
  wire [31:0] input_base = config_q[32+:32];
  wire [31:0] weight_base = config_q[64+:32];
  wire [31:0] matrix = config_q[96+:32];
  wire [31:0] kernel = config_q[128+:32];
  wire [31:0] spatial = config_q[160+:32];
  wire [31:0] channels = config_q[192+:32];
  wire [31:0] quant = config_q[224+:32];
  logic done_q, error_q, class_valid_q;
  logic [10:0] rows_q, cols_q, class_index_q;
  logic response_q, scratch_pending_q;

  wire engine_ready, engine_done, engine_error, engine_class_valid;
  wire [10:0] engine_rows, engine_cols, engine_class_index;
  wire scratch_req_ready, scratch_rsp_valid, scratch_rsp_error;
  wire [31:0] scratch_rsp_data;
  wire engine_start = command_q == ISSUE;
  wire busy = command_q != IDLE;
  wire aligned = req_addr[1:0] == 0;
  wire config_access = aligned && req_addr >= MODE && req_addr <= QUANT;
  wire [2:0] config_index = req_addr[4:2] - 3'd2;  // Modulo 8 maps 0x008..0x024.
  wire [7:0] config_bit = {config_index, 5'b0};
  wire [31:0] config_word = config_q[config_bit+:32];
  wire scratch_address = aligned && req_addr >= OUTPUT_FIRST && req_addr <= BIAS_TOP;
  wire scratch_forward = scratch_address && !busy;
  wire scratch_req_valid = rst_n && req_valid && !response_q && !scratch_pending_q && scratch_forward;
  wire [31:0] write_mask = {{8{req_wstrb[3]}}, {8{req_wstrb[2]}}, {8{req_wstrb[1]}}, {8{req_wstrb[0]}}};
  wire [31:0] masked_data = req_wdata & write_mask;
  wire request_fire = req_valid && req_ready;

  assign busy_o = busy;
  assign retire_ok_o = command_q == ACTIVE && engine_done && !engine_error;
  assign retire_err_o = command_q == ACTIVE && engine_error;
  assign gemm_o = mode[2:0] == 3'd4;
  assign m_o = matrix[10:0];
  assign n_o = matrix[26:16];
  assign k_o = kernel[9:0];

  assign req_ready = rst_n && !response_q && !scratch_pending_q &&
                     (!req_valid || !scratch_forward || scratch_req_ready);
  assign rsp_valid = rst_n && response_q;

  morphcore_npu_operator u_engine (
    .clk(clk), .rst_n(rst_n), .job_valid(engine_start), .job_ready(engine_ready), .job_busy(),
    .job_done(engine_done), .job_error(engine_error),
    .job_op(mode[2:0]), .job_precision(mode[5:4]), .job_m(matrix[10:0]), .job_n(matrix[26:16]),
    .job_k(kernel[9:0]), .job_argmax(mode[12]),
    .job_h(spatial[7:0]), .job_w(spatial[23:16]), .job_cin(channels[9:0]), .job_cout(channels[26:16]),
    .job_stride2(mode[10]), .job_pad(mode[11]), .job_bias(mode[8]), .job_relu(mode[9]),
    .job_multiplier(quant[15:0]), .job_shift(quant[21:16]),
    .job_input_base(input_base), .job_weight_base(weight_base),
    .output_h(engine_rows), .output_w(engine_cols),
    .class_valid(engine_class_valid), .class_index(engine_class_index),
    .mem_req_valid(mem_req_valid), .mem_req_ready(mem_req_ready), .mem_req_addr(mem_req_addr),
    .mem_rsp_valid(mem_rsp_valid), .mem_rsp_error(mem_rsp_error), .mem_rsp_data(mem_rsp_data),
    .mem_rsp_ready(mem_rsp_ready),
    .host_req_valid(scratch_req_valid), .host_req_write(req_write), .host_req_addr(req_addr[9:2]),
    .host_req_wdata(req_wdata), .host_req_wstrb(req_wstrb), .host_req_ready(scratch_req_ready),
    .host_rsp_valid(scratch_rsp_valid), .host_rsp_ready(scratch_pending_q),
    .host_rsp_error(scratch_rsp_error), .host_rsp_rdata(scratch_rsp_data)
  );

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      command_q <= IDLE;
      response_q <= 1'b0;
      scratch_pending_q <= 1'b0;
      rsp_rdata <= '0;
      rsp_error <= 1'b0;
      done_q <= 1'b0;
      error_q <= 1'b0;
      class_valid_q <= 1'b0;
      class_index_q <= '0;
      rows_q <= '0;
      cols_q <= '0;
      config_q <= '0;
    end else begin
      if (rsp_valid && rsp_ready)
        response_q <= 1'b0;
      if (scratch_pending_q && scratch_rsp_valid) begin
        scratch_pending_q <= 1'b0;
        response_q <= 1'b1;
        rsp_rdata <= scratch_rsp_data;
        rsp_error <= scratch_rsp_error;
      end

      if (engine_start && engine_ready)
        command_q <= ACTIVE;
      if (command_q == ACTIVE && (engine_done || engine_error)) begin
        command_q <= IDLE;
        done_q <= engine_done && !engine_error;
        error_q <= engine_error;
        if (!engine_error) begin
          rows_q <= engine_rows;
          cols_q <= engine_cols;
          class_valid_q <= engine_class_valid;
          class_index_q <= engine_class_index;
        end
      end

      if (request_fire) begin
        rsp_rdata <= '0;
        rsp_error <= 1'b0;
        response_q <= !scratch_forward;
        if (scratch_forward)
          scratch_pending_q <= 1'b1;
        else if (!aligned || scratch_address)
          rsp_error <= 1'b1;
        else if (req_write) begin
          if (req_addr == CONTROL) begin
            if (masked_data[31:1] != 0 || (masked_data[0] && busy))
              rsp_error <= 1'b1;
            else if (masked_data[0]) begin
              // Descriptor writes are blocked from this edge until completion,
              // so the engine sees the exact values that the host committed.
              command_q <= ISSUE;
              done_q <= 1'b0;
              error_q <= 1'b0;
              rows_q <= '0;
              cols_q <= '0;
              class_valid_q <= 1'b0;
              class_index_q <= '0;
            end
          end else if (config_access && !busy)
            config_q[config_bit+:32] <= (config_word & ~write_mask) | masked_data;
          else
            rsp_error <= 1'b1;
        end else if (config_access)
          rsp_rdata <= config_word;
        else begin
          case (req_addr)
            STATUS: rsp_rdata <= {29'b0, error_q, done_q, busy};
            RESULT_DIMS: rsp_rdata <= {5'b0, cols_q, 5'b0, rows_q};
            CLASS: rsp_rdata <= {class_valid_q, 20'b0, class_index_q};
            OUTPUT_OFFSET: rsp_rdata <= OUTPUT_FIRST;
            BIAS_TOP_OFFSET: rsp_rdata <= BIAS_TOP;
            default: rsp_error <= 1'b1;
          endcase
        end
      end
    end
  end
endmodule
