module morphcore_npu_post (
  input  wire        clk, rst_n,
  input  wire        job_valid,
  output wire        job_ready, job_busy,
  input  wire [10:0] job_m, job_n,
  input  wire [9:0]  job_k,
  input  wire [31:0] job_a_base, job_b_base,
  input  wire [1:0]  job_precision,  // 0=INT4, 1=INT8, 2=INT16
  input  wire [15:0] job_multiplier,
  input  wire [5:0]  job_shift,
  input  wire        job_bias, job_relu, job_argmax,
  output logic       job_done, job_error,
  output wire        class_valid,
  output wire [10:0] class_index,

  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready,

  input  wire        host_req_valid, host_req_write,
  input  wire [7:0]  host_req_addr,  // 32-bit SRAM word index, not byte address
  input  wire [31:0] host_req_wdata,
  input  wire [3:0]  host_req_wstrb,
  output wire        host_req_ready, host_rsp_valid,
  input  wire        host_rsp_ready,
  output logic       host_rsp_error,
  output logic [31:0] host_rsp_rdata
);
  typedef enum logic [3:0] {
    IDLE, VALIDATE, CAPACITY, START, WORK, BIAS_REQ, BIAS_WAIT,
    QUANT_REQ, QUANT_WAIT, STORE_REQ, STORE_WAIT, DRAIN, HOST_WAIT, HOST_RESPONSE
  } state_t;
  state_t state_q;
  logic [10:0] m_q, n_q;
  logic [9:0] k_q;
  logic [31:0] a_base_q, b_base_q;
  logic [1:0] precision_q;
  logic [15:0] multiplier_q;
  logic [5:0] shift_q;
  logic bias_enable_q, relu_q, argmax_q;
  logic [31:0] bias_q;
  logic [7:0] rows_remaining_q, words_used_q, row_words_q;
  logic [7:0] output_word_q, stride_scan_q, row_scan_q;
  logic [3:0] address_steps_q;
  logic [3:0] low_nibble_q, write_mask_q;
  logic [31:0] write_data_q;

  wire gemm_job_ready, gemm_job_done, gemm_job_error;
  wire raw_valid;
  wire [10:0] raw_row, raw_col;
  wire [47:0] raw_data;
  wire scratch_req_ready, scratch_rsp_valid, scratch_rsp_error;
  wire [31:0] scratch_rsp_data;
  wire quant_in_ready, quant_out_valid;
  wire [48:0] quant_score;
  wire [15:0] quant_data;
  wire gemm_start_valid = state_q == START;
  wire quant_start_valid = state_q == QUANT_REQ;
  wire quant_result_ready = state_q == QUANT_WAIT && address_steps_q == 0;
  wire best_valid;
  wire [10:0] best_index;

  wire is_int4 = precision_q == 2'd0;
  wire is_int8 = precision_q == 2'd1;
  wire [10:0] last_col = n_q - 11'd1;
  wire [9:0] words_per_row = (is_int4 ? {2'b0, last_col[10:3]} :
                              is_int8 ? {1'b0, last_col[10:2]} : last_col[10:1]) + 10'd1;
  wire [8:0] next_words_used = {1'b0, words_used_q} + {1'b0, row_words_q};
  wire [7:0] col_word = is_int4 ? raw_col[10:3] :
                        is_int8 ? raw_col[9:2] : raw_col[8:1];

  // STRB is byte-granular. An even INT4 waits for the next nibble in its
  // byte, unless it is the last column. Each row starts at a word boundary.
  wire save_nibble = is_int4 && !raw_col[0] && raw_col != last_col;
  wire [7:0] int4_pair = raw_col[0] ? {quant_data[3:0], low_nibble_q} :
                                     {4'b0, quant_data[3:0]};
  wire [1:0] byte_lane = is_int4 ? raw_col[2:1] : raw_col[1:0];
  wire store_done = state_q == STORE_WAIT && scratch_rsp_valid;
  wire quant_fire = state_q == QUANT_WAIT && quant_out_valid && address_steps_q == 0;
  wire raw_ready = state_q == DRAIN || store_done || (quant_fire && save_nibble);

  wire host_address_ok = host_req_addr >= 8'd8;
  wire host_select = state_q == IDLE && !job_valid && host_req_valid && host_address_ok;
  wire scratch_req_valid = host_select || state_q == BIAS_REQ || state_q == STORE_REQ;
  wire scratch_req_write = (host_select && host_req_write) || state_q == STORE_REQ;
  wire [7:0] scratch_req_word = host_select ? host_req_addr :
                                state_q == BIAS_REQ ? 8'hff - raw_col[7:0] : output_word_q;
  wire [31:0] scratch_req_data = host_select ? host_req_wdata : write_data_q;
  wire [3:0] scratch_req_strb = host_select ? host_req_wstrb : write_mask_q;
  wire scratch_rsp_ready = state_q == HOST_WAIT || state_q == BIAS_WAIT || state_q == STORE_WAIT;

  assign job_ready = rst_n && state_q == IDLE;
  assign job_busy = rst_n && !(state_q == IDLE || state_q == HOST_WAIT || state_q == HOST_RESPONSE);
  assign class_valid = job_done && argmax_q && best_valid;
  assign class_index = class_valid ? best_index : 11'b0;
  assign host_req_ready = rst_n && state_q == IDLE && !job_valid &&
                          (!host_address_ok || scratch_req_ready);
  assign host_rsp_valid = rst_n && state_q == HOST_RESPONSE;

  morphcore_npu_gemm_core #(.SCRATCH_PORT(1'b1)) u_gemm (
    .clk(clk), .rst_n(rst_n),
    .job_valid(gemm_start_valid), .job_ready(gemm_job_ready), .job_busy(),
    .job_m(m_q), .job_n(n_q), .job_k(k_q), .job_a_base(a_base_q), .job_b_base(b_base_q),
    .job_done(gemm_job_done), .job_error(gemm_job_error),
    .mem_req_valid(mem_req_valid), .mem_req_ready(mem_req_ready), .mem_req_addr(mem_req_addr),
    .mem_rsp_valid(mem_rsp_valid), .mem_rsp_error(mem_rsp_error), .mem_rsp_data(mem_rsp_data),
    .mem_rsp_ready(mem_rsp_ready),
    .result_valid(raw_valid), .result_ready(raw_ready), .result_row(raw_row), .result_col(raw_col), .result_data(raw_data),
    .scratch_req_valid(scratch_req_valid), .scratch_req_ready(scratch_req_ready),
    .scratch_req_write(scratch_req_write), .scratch_req_word(scratch_req_word),
    .scratch_req_data(scratch_req_data), .scratch_req_strb(scratch_req_strb),
    .scratch_rsp_valid(scratch_rsp_valid), .scratch_rsp_data(scratch_rsp_data),
    .scratch_rsp_ready(scratch_rsp_ready), .scratch_rsp_error(scratch_rsp_error)
  );

  morphcore_requant u_requant (
    .clk(clk), .rst_n(rst_n), .in_valid(quant_start_valid), .in_ready(quant_in_ready),
    .in_acc(raw_data), .in_bias(bias_q), .in_relu(relu_q), .in_multiplier(multiplier_q),
    .in_shift(shift_q), .in_precision(precision_q), .out_valid(quant_out_valid),
    .out_ready(quant_result_ready),
    .out_score(quant_score), .out_data(quant_data)
  );

  morphcore_argmax u_argmax (
    .clk(clk), .rst_n(rst_n), .clear(job_ready && job_valid),
    .update(quant_fire && argmax_q), .score(quant_score), .index(raw_col),
    .best_valid(best_valid), .best_index(best_index)
  );

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state_q <= IDLE;
      job_done <= 1'b0;
      job_error <= 1'b0;
      argmax_q <= 1'b0;
      address_steps_q <= 4'b0;
    end else begin
      // Build 8 + row * row_words + column_word while quantizing.
      // The capacity check bounds every valid address by 255.
      if (address_steps_q != 0) begin
        if (row_scan_q[0]) output_word_q <= output_word_q + stride_scan_q;
        stride_scan_q <= stride_scan_q << 1;
        row_scan_q <= row_scan_q >> 1;
        address_steps_q <= address_steps_q - 4'd1;
      end
      case (state_q)
        IDLE: if (job_valid) begin
          m_q <= job_m; n_q <= job_n; k_q <= job_k;
          a_base_q <= job_a_base; b_base_q <= job_b_base;
          precision_q <= job_precision;
          multiplier_q <= job_multiplier;
          shift_q <= job_shift;
          bias_enable_q <= job_bias; relu_q <= job_relu; argmax_q <= job_argmax;
          job_done <= 1'b0;
          job_error <= 1'b0;
          state_q <= VALIDATE;
        end else if (host_req_valid && host_req_ready) begin
          if (host_address_ok)
            state_q <= HOST_WAIT;
          else begin
            host_rsp_rdata <= '0;
            host_rsp_error <= 1'b1;
            state_q <= HOST_RESPONSE;
          end
        end
        VALIDATE: begin
          if (m_q == 0 || m_q > 11'd248 || n_q == 0 || n_q > 11'd1024 ||
              k_q == 0 || k_q > 10'd784 || a_base_q[1:0] != 0 || b_base_q[1:0] != 0 ||
              precision_q == 2'd3 || words_per_row > 10'd248 ||
              (bias_enable_q && n_q >= 11'd248) || (argmax_q && m_q != 1)) begin
            job_error <= 1'b1;
            state_q <= IDLE;
          end else begin
            rows_remaining_q <= m_q[7:0];
            words_used_q <= bias_enable_q ? n_q[7:0] : 8'b0;
            row_words_q <= words_per_row[7:0];
            state_q <= CAPACITY;
          end
        end
        CAPACITY: begin
          if (next_words_used > 9'd248) begin
            job_error <= 1'b1;
            state_q <= IDLE;
          end else begin
            words_used_q <= next_words_used[7:0];
            rows_remaining_q <= rows_remaining_q - 8'd1;
            if (rows_remaining_q == 8'd1) state_q <= START;
          end
        end
        START: if (gemm_job_ready) state_q <= WORK;
        WORK: begin
          if (gemm_job_error || gemm_job_done) begin
            job_error <= gemm_job_error;
            job_done <= gemm_job_done;
            state_q <= IDLE;
          end else if (raw_valid) begin
            output_word_q <= 8'd8 + col_word;
            stride_scan_q <= row_words_q;
            row_scan_q <= raw_row[7:0];
            address_steps_q <= 4'd8;
            bias_q <= '0;
            state_q <= bias_enable_q ? BIAS_REQ : QUANT_REQ;
          end
        end
        BIAS_REQ: if (scratch_req_ready) state_q <= BIAS_WAIT;
        BIAS_WAIT: if (scratch_rsp_valid) begin
          bias_q <= scratch_rsp_data;
          state_q <= scratch_rsp_error ? DRAIN : QUANT_REQ;
        end
        QUANT_REQ: if (quant_in_ready) state_q <= QUANT_WAIT;
        QUANT_WAIT: if (quant_fire) begin
          if (save_nibble) begin
            low_nibble_q <= quant_data[3:0];
            state_q <= WORK;
          end else begin
            if (is_int4 || is_int8) begin
              write_data_q <= {24'b0, is_int4 ? int4_pair : quant_data[7:0]} << {byte_lane, 3'b0};
              write_mask_q <= byte_lane == 0 ? 4'b1111 : 4'b0001 << byte_lane;
            end else begin
              write_data_q <= raw_col[0] ? {quant_data, 16'b0} : {16'b0, quant_data};
              write_mask_q <= raw_col[0] ? 4'b1100 : 4'b1111;
            end
            state_q <= STORE_REQ;
          end
        end
        STORE_REQ: if (scratch_req_ready) state_q <= STORE_WAIT;
        STORE_WAIT: if (scratch_rsp_valid) state_q <= scratch_rsp_error ? DRAIN : WORK;
        DRAIN: if (gemm_job_done || gemm_job_error) begin
          job_error <= 1'b1;
          state_q <= IDLE;
        end
        HOST_WAIT: if (scratch_rsp_valid) begin
          host_rsp_rdata <= scratch_rsp_data;
          host_rsp_error <= scratch_rsp_error;
          state_q <= HOST_RESPONSE;
        end
        HOST_RESPONSE: if (host_rsp_ready) state_q <= IDLE;
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
