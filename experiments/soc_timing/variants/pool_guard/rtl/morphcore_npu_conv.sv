// GEMM and CNN operators share the post-processor, DMA and single-port SRAM.
module morphcore_npu_operator (
  input  wire        clk, rst_n, job_valid,
  output wire        job_ready, job_busy,
  output logic       job_done, job_error,
  input  wire [2:0]  job_op,
  input  wire [1:0]  job_precision,
  input  wire [10:0] job_m, job_n,
  input  wire [9:0]  job_k,
  input  wire        job_argmax,
  output wire        class_valid,
  output wire [10:0] class_index,
  input  wire [7:0]  job_h, job_w,
  input  wire [9:0]  job_cin,
  input  wire [10:0] job_cout,
  input  wire        job_stride2, job_pad, job_bias, job_relu,
  input  wire [15:0] job_multiplier,
  input  wire [5:0]  job_shift,
  input  wire [31:0] job_input_base, job_weight_base,
  output logic [10:0] output_h, output_w,

  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready,

  input  wire        host_req_valid, host_req_write,
  input  wire [7:0]  host_req_addr,
  input  wire [31:0] host_req_wdata,
  input  wire [3:0] host_req_wstrb,
  output wire        host_req_ready, host_rsp_valid, host_rsp_error,
  input  wire        host_rsp_ready,
  output wire [31:0] host_rsp_rdata
);
  typedef enum logic [3:0] {IDLE, SHAPE, PRODUCTS, LIMITS, CHECK, START_CONV, CONV, START_POOL, POOL} state_t;
  state_t state_q;
  logic [2:0] op_q;
  logic [1:0] precision_q;
  logic [10:0] m_q, n_q;
  logic [9:0] k_q;
  logic argmax_q;
  logic [7:0] height_q, width_q;
  logic [9:0] cin_q, terms_q;
  logic [10:0] cout_q, positions_q;
  logic stride2_q, pad_q, bias_q, relu_q;
  logic [15:0] multiplier_q;
  logic [5:0] shift_q;
  logic [31:0] input_base_q, weight_base_q;

  wire gemm = op_q == 3'd4;
  wire pooling = !op_q[2] && op_q[1];
  wire kernel3 = op_q == 3'd1;
  wire average = op_q == 3'd3;
  wire [9:0] kernel_width = pooling ? 10'd2 : kernel3 ? 10'd3 : 10'd1;
  wire [9:0] padding = pad_q ? 10'd2 : 10'd0;
  wire [9:0] height_with_pad = {2'b0, height_q} + padding;
  wire [9:0] width_with_pad = {2'b0, width_q} + padding;
  wire [9:0] h_extent = height_with_pad - kernel_width;
  wire [9:0] w_extent = width_with_pad - kernel_width;
  wire [7:0] result_height = 8'((stride2_q ? h_extent >> 1 : h_extent) + 10'd1);
  wire [7:0] result_width = 8'((stride2_q ? w_extent >> 1 : w_extent) + 10'd1);
  // CNN shape, storage bounds and address overflow are checked once per job.
  logic [7:0] result_height_q, result_width_q;
  logic [15:0] spatial_size_q, positions_full_q;
  logic [13:0] term_count_q;
  logic [25:0] input_bytes_q;
  logic [24:0] weight_bytes_q;
  logic [26:0] output_words_q;
  logic input_overflow_q, weight_overflow_q;
  wire [13:0] term_count = kernel3 ? ({4'b0, cin_q} << 3) + {4'b0, cin_q} :
                                                   {4'b0, cin_q};
  wire [10:0] words_per_position = precision_q == 2'd0 ? (cout_q + 11'd7) >> 3 :
                                   precision_q == 2'd1 ? (cout_q + 11'd3) >> 2 :
                                                            (cout_q + 11'd1) >> 1;
  wire [32:0] input_end = {1'b0, input_base_q} + {7'b0, input_bytes_q} - 33'd1;
  wire [32:0] weight_end = {1'b0, weight_base_q} + {8'b0, weight_bytes_q} - 33'd1;
  wire pool_config_ok = stride2_q && !pad_q && !bias_q && !relu_q &&
                        precision_q == 2'd1 && cout_q == {1'b0, cin_q};
  wire conv_config_ok = (kernel3 || !pad_q) && precision_q < 2'd3 &&
                        term_count_q <= 14'd784 && !weight_overflow_q;
  wire cnn_ok = !op_q[2] && !argmax_q && height_q != 0 && width_q != 0 && cin_q != 0 &&
                 cout_q != 0 && cout_q <= 11'd1024 &&
                 height_with_pad >= kernel_width && width_with_pad >= kernel_width &&
                 positions_full_q != 0 && output_words_q <= 27'd248 &&
                 !input_overflow_q && (pooling ? pool_config_ok : conv_config_ok);

  // GEMM's post-processor owns the full matrix and scratch capacity checks.
  wire task_ok = gemm ? !stride2_q && !pad_q : cnn_ok;
  wire start_conv = state_q == START_CONV;
  wire [10:0] post_m = gemm ? m_q : positions_q;
  wire [10:0] post_n = gemm ? n_q : cout_q;
  wire [9:0] post_k = gemm ? k_q : terms_q;
  wire [31:0] post_a_base = gemm ? input_base_q : 32'd0;
  wire [31:0] post_b_base = gemm ? weight_base_q : 32'h80000000;
  wire post_argmax = gemm && argmax_q;
  wire start_pool = state_q == START_POOL;
  wire pool_active = state_q == POOL;
  wire host_active = state_q == IDLE && !job_valid;
  wire post_ready, post_done, post_error, post_class_valid;
  wire [10:0] post_class_index;
  wire post_req_valid, post_req_ready, post_rsp_valid, post_rsp_ready, post_rsp_error;
  wire [31:0] post_req_addr, post_rsp_data;
  wire fetch_gemm_req_ready, fetch_gemm_rsp_valid, fetch_gemm_rsp_error;
  wire [31:0] fetch_gemm_rsp_data;
  wire fetch_gemm_req_valid = !gemm && post_req_valid;
  wire fetch_gemm_rsp_ready = !gemm && post_rsp_ready;
  wire fetch_req_valid, fetch_rsp_ready;
  wire [31:0] fetch_addr;
  wire pool_mem_valid, pool_mem_rsp_ready, pool_done, pool_error;
  wire [31:0] pool_addr;
  wire pool_store_valid, pool_store_rsp_ready;
  wire [7:0] pool_store_word;
  wire [31:0] pool_store_data;
  wire sram_req_ready, sram_rsp_valid;
  wire post_host_valid = pool_active ? pool_store_valid : host_active && host_req_valid;
  wire post_host_write = pool_active ? 1'b1 : host_req_write;
  wire [7:0] post_host_addr = pool_active ? pool_store_word : host_req_addr;
  wire [31:0] post_host_wdata = pool_active ? pool_store_data : host_req_wdata;
  wire [3:0] post_host_strb = pool_active ? 4'hf : host_req_wstrb;
  wire post_host_rsp_ready = pool_active ? pool_store_rsp_ready : state_q == IDLE && host_rsp_ready;

  assign job_ready = state_q == IDLE && post_ready;
  assign job_busy = rst_n && state_q != IDLE;
  assign host_req_ready = host_active && sram_req_ready;
  assign host_rsp_valid = state_q == IDLE && sram_rsp_valid;
  assign mem_req_valid = pool_active ? pool_mem_valid : gemm ? post_req_valid : fetch_req_valid;
  assign mem_req_addr = pool_active ? pool_addr : gemm ? post_req_addr : fetch_addr;
  assign mem_rsp_ready = pool_active ? pool_mem_rsp_ready : gemm ? post_rsp_ready : fetch_rsp_ready;
  assign post_req_ready = gemm ? mem_req_ready : fetch_gemm_req_ready;
  assign post_rsp_valid = gemm ? mem_rsp_valid : fetch_gemm_rsp_valid;
  assign post_rsp_data = gemm ? mem_rsp_data : fetch_gemm_rsp_data;
  assign post_rsp_error = gemm ? mem_rsp_error : fetch_gemm_rsp_error;
  assign class_valid = job_done && gemm && post_class_valid;
  assign class_index = class_valid ? post_class_index : 11'b0;

  morphcore_npu_post u_post (
    .clk(clk), .rst_n(rst_n), .job_valid(start_conv), .job_ready(post_ready), .job_busy(),
    .job_m(post_m), .job_n(post_n), .job_k(post_k),
    .job_a_base(post_a_base), .job_b_base(post_b_base), .job_precision(precision_q),
    .job_multiplier(multiplier_q), .job_shift(shift_q), .job_bias(bias_q),
    .job_relu(relu_q), .job_argmax(post_argmax), .job_done(post_done), .job_error(post_error),
    .class_valid(post_class_valid), .class_index(post_class_index),
    .mem_req_valid(post_req_valid), .mem_req_ready(post_req_ready), .mem_req_addr(post_req_addr),
    .mem_rsp_valid(post_rsp_valid), .mem_rsp_error(post_rsp_error), .mem_rsp_data(post_rsp_data),
    .mem_rsp_ready(post_rsp_ready),
    .host_req_valid(post_host_valid), .host_req_write(post_host_write),
    .host_req_addr(post_host_addr), .host_req_wdata(post_host_wdata), .host_req_wstrb(post_host_strb),
    .host_req_ready(sram_req_ready), .host_rsp_valid(sram_rsp_valid), .host_rsp_ready(post_host_rsp_ready),
    .host_rsp_error(host_rsp_error), .host_rsp_rdata(host_rsp_rdata)
  );

  morphcore_conv_fetch u_fetch (
    .clk(clk), .rst_n(rst_n), .kernel3(kernel3), .stride2(stride2_q), .pad(pad_q),
    .height(height_q), .width(width_q), .out_width(output_w[7:0]), .cin(cin_q),
    .terms(terms_q), .cout(cout_q), .positions(positions_q),
    .input_base(input_base_q), .weight_base(weight_base_q),
    .gemm_req_valid(fetch_gemm_req_valid), .gemm_req_ready(fetch_gemm_req_ready), .gemm_req_addr(post_req_addr),
    .gemm_rsp_valid(fetch_gemm_rsp_valid), .gemm_rsp_ready(fetch_gemm_rsp_ready),
    .gemm_rsp_data(fetch_gemm_rsp_data), .gemm_rsp_error(fetch_gemm_rsp_error),
    .mem_req_valid(fetch_req_valid), .mem_req_ready(mem_req_ready), .mem_req_addr(fetch_addr),
    .mem_rsp_valid(mem_rsp_valid), .mem_rsp_error(mem_rsp_error), .mem_rsp_data(mem_rsp_data),
    .mem_rsp_ready(fetch_rsp_ready)
  );

  morphcore_pool2d u_pool (
    .clk(clk), .rst_n(rst_n), .start(start_pool), .average(average),
    .width(width_q), .out_height(output_h[7:0]), .out_width(output_w[7:0]), .channels(cin_q),
    .input_base(input_base_q), .done(pool_done), .error(pool_error),
    .mem_req_valid(pool_mem_valid), .mem_req_ready(mem_req_ready), .mem_req_addr(pool_addr),
    .mem_rsp_valid(mem_rsp_valid), .mem_rsp_error(mem_rsp_error), .mem_rsp_data(mem_rsp_data),
    .mem_rsp_ready(pool_mem_rsp_ready), .store_valid(pool_store_valid), .store_ready(sram_req_ready),
    .store_word(pool_store_word), .store_data(pool_store_data), .store_rsp_valid(sram_rsp_valid),
    .store_rsp_error(host_rsp_error), .store_rsp_ready(pool_store_rsp_ready)
  );

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state_q <= IDLE;
      job_done <= 1'b0;
      job_error <= 1'b0;
      output_h <= 0;
      output_w <= 0;
    end else begin
      case (state_q)
        IDLE: if (job_valid && job_ready) begin
          op_q <= job_op; precision_q <= job_precision;
          m_q <= job_m; n_q <= job_n; k_q <= job_k; argmax_q <= job_argmax;
          height_q <= job_h; width_q <= job_w; cin_q <= job_cin; cout_q <= job_cout;
          stride2_q <= job_stride2; pad_q <= job_pad; bias_q <= job_bias; relu_q <= job_relu;
          multiplier_q <= job_multiplier; shift_q <= job_shift;
          input_base_q <= job_input_base; weight_base_q <= job_weight_base;
          output_h <= 0; output_w <= 0;
          job_done <= 1'b0;
          job_error <= 1'b0;
          // GEMM uses its own checker and retains the existing one-cycle dispatch.
          state_q <= job_op == 3'd4 ? CHECK : SHAPE;
        end
        SHAPE: begin
          result_height_q <= result_height;
          result_width_q <= result_width;
          spatial_size_q <= 16'(height_q) * width_q;
          term_count_q <= term_count;
          state_q <= PRODUCTS;
        end
        PRODUCTS: begin
          positions_full_q <= 16'(result_height_q) * result_width_q;
          input_bytes_q <= 26'(spatial_size_q) * cin_q;
          weight_bytes_q <= 25'(term_count_q) * cout_q;
          state_q <= LIMITS;
        end
        LIMITS: begin
          output_words_q <= 27'(positions_full_q) * words_per_position +
                            (bias_q ? 27'(cout_q) : 27'd0);
          input_overflow_q <= input_end[32];
          weight_overflow_q <= weight_end[32];
          state_q <= CHECK;
        end
        CHECK: if (task_ok) begin
          output_h <= gemm ? m_q : {3'b0, result_height_q};
          output_w <= gemm ? n_q : {3'b0, result_width_q};
          if (!gemm) begin
            positions_q <= positions_full_q[10:0];
            terms_q <= term_count_q[9:0];
          end
          state_q <= pooling ? START_POOL : START_CONV;
        end else begin
          job_error <= 1'b1;
          state_q <= IDLE;
        end
        START_CONV: if (post_ready) state_q <= CONV;
        CONV: if (post_done || post_error) begin
          job_done <= post_done;
          job_error <= post_error;
          state_q <= IDLE;
        end
        START_POOL: state_q <= POOL;
        POOL: if (pool_done || pool_error) begin
          job_done <= pool_done;
          job_error <= pool_error;
          state_q <= IDLE;
        end
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule

module morphcore_npu_conv (
  input  wire        clk, rst_n, job_valid,
  output wire        job_ready, job_busy,
  output logic       job_done, job_error,
  input  wire [1:0]  job_op, job_precision,
  input  wire [7:0]  job_h, job_w,
  input  wire [9:0]  job_cin,
  input  wire [10:0] job_cout,
  input  wire        job_stride2, job_pad, job_bias, job_relu,
  input  wire [15:0] job_multiplier,
  input  wire [5:0]  job_shift,
  input  wire [31:0] job_input_base, job_weight_base,
  output logic [7:0] output_h, output_w,

  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready,

  input  wire        host_req_valid, host_req_write,
  input  wire [7:0]  host_req_addr,
  input  wire [31:0] host_req_wdata,
  input  wire [3:0] host_req_wstrb,
  output wire        host_req_ready, host_rsp_valid, host_rsp_error,
  input  wire        host_rsp_ready,
  output wire [31:0] host_rsp_rdata
);
  wire [10:0] result_rows, result_cols;
  assign output_h = result_rows[7:0];
  assign output_w = result_cols[7:0];

  morphcore_npu_operator u_operator (
    .job_op({1'b0, job_op}), .job_m(11'd0), .job_n(11'd0), .job_k(10'd0),
    .job_argmax(1'b0), .class_valid(), .class_index(),
    .output_h(result_rows), .output_w(result_cols), .*
  );
endmodule
