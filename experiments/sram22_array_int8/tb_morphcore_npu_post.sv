module tb_morphcore_npu_post;
  reg clk = 0;
  always #5 clk = ~clk;
  reg rst_n = 0;
  reg job_valid = 0;
  wire job_ready, job_busy, job_done, job_error;
  reg [10:0] job_m, job_n;
  reg [9:0] job_k;
  reg [31:0] job_a_base = 32'h1000, job_b_base = 32'h2000;
  reg [1:0] job_precision;
  reg [15:0] job_multiplier;
  reg [5:0] job_shift;
  reg job_bias, job_relu, job_argmax;
  wire class_valid;
  wire [10:0] class_index;

  wire mem_req_valid;
  wire [31:0] mem_req_addr;
  wire mem_rsp_ready;
  wire mem_req_ready;
  reg mem_rsp_valid = 0, mem_rsp_error = 0;
  reg [31:0] mem_rsp_data = 0;
  reg host_req_valid = 0, host_req_write = 0, host_rsp_ready = 0;
  reg [7:0] host_req_addr;
  reg [31:0] host_req_wdata;
  reg [3:0] host_req_wstrb = 4'hf;
  wire host_req_ready, host_rsp_valid, host_rsp_error;
  wire [31:0] host_rsp_rdata;
  morphcore_npu_post dut (.*);

  integer scenario = 0, cycle = 0, request_count = 0, delay_left = -1;
  reg [31:0] pending_addr;
  reg inject_mem_error = 0;
  assign mem_req_ready = (cycle % 4 != 0) && delay_left < 0 && !mem_rsp_valid;

  function automatic integer value_at(input bit is_b, input integer index, term);
    if (scenario == 0)
      value_at = is_b ? 10 + 2*index : 50;
    else if (scenario == 4) begin
      if (!is_b) value_at = 1;
      else case (index)
        1, 3: value_at = -2;
        default: value_at = -9 - index;
      endcase
    end else if (scenario == 3)
      value_at = is_b ? -11 : (index % 49) - 24;
    else if (is_b)
      value_at = (index*7 + term*3 + 4) % 23 - 11;
    else
      value_at = (index*3 + term*5 + 1) % 19 - 9;
  endfunction

  function automatic [31:0] source_word(input [31:0] address);
    integer word_index, vector_index, term, lane;
    bit is_b;
    begin
      is_b = address >= 32'h2000;
      word_index = (address - (is_b ? 32'h2000 : 32'h1000)) / 4;
      vector_index = 4 * (word_index / job_k);
      term = word_index % job_k;
      for (lane = 0; lane < 4; lane = lane + 1)
        source_word[lane*8+:8] = 8'(value_at(is_b, vector_index + lane, term));
    end
  endfunction

  always @(posedge clk) begin
    if (!rst_n) begin
      cycle <= 0;
      delay_left <= -1;
      mem_rsp_valid <= 0;
      request_count <= 0;
    end else begin
      cycle <= cycle + 1;
      if (mem_req_valid && mem_req_ready) begin
        pending_addr <= mem_req_addr;
        delay_left <= 1 + cycle % 3;
        request_count <= request_count + 1;
      end else if (delay_left == 0) begin
        mem_rsp_valid <= 1;
        mem_rsp_data <= source_word(pending_addr);
        mem_rsp_error <= inject_mem_error;
        delay_left <= -1;
      end else if (delay_left > 0)
        delay_left <= delay_left - 1;
      if (mem_rsp_valid && mem_rsp_ready) begin
        mem_rsp_valid <= 0;
        mem_rsp_error <= 0;
      end
    end
  end

  function automatic integer channel_bias(input integer col);
    if (scenario == 0) channel_bias = 0;
    else if (scenario == 2 && col == 0) channel_bias = 2147483647;
    else if (scenario == 2 && col == 1) channel_bias = -2147483647-1;
    else channel_bias = 17*col - 23;
  endfunction

  task automatic host(input bit wr, input integer addr, input [31:0] wd,
                      input bit expect_error, output reg [31:0] rd);
    begin
      @(negedge clk);
      host_req_write = wr;
      host_req_addr = 8'(addr);
      host_req_wdata = wd;
      host_req_valid = 1;
      #1;
      while (!host_req_ready) @(negedge clk);
      @(negedge clk);
      host_req_valid = 0;
      while (!host_rsp_valid) @(negedge clk);
      rd = host_rsp_rdata;
      repeat (2) begin
        @(negedge clk);
        if (!host_rsp_valid || host_rsp_error !== expect_error || host_rsp_rdata !== rd)
          $fatal(1, "Host response changed at word %0d", addr);
      end
      host_rsp_ready = 1;
      @(negedge clk);
      host_rsp_ready = 0;
    end
  endtask

  task automatic start_job;
    begin
      @(negedge clk);
      while (!job_ready) @(negedge clk);
      job_valid = 1;
      @(negedge clk);
      job_valid = 0;
    end
  endtask

  task automatic run_case(input integer id, m, n, k, bits, multiplier, shift,
                          input bit bias_enable, relu_enable, classify);
    integer col, words, word_index;
    reg [31:0] observed;
    begin
      scenario = id;
      job_m = 11'(m); job_n = 11'(n); job_k = 10'(k);
      job_precision = bits == 4 ? 0 : bits == 8 ? 1 : 2;
      job_multiplier = 16'(multiplier); job_shift = 6'(shift);
      job_bias = bias_enable; job_relu = relu_enable; job_argmax = classify;
      if (bias_enable) begin
        for (col = 0; col < n; col = col + 1)
          host(1, 255-col, channel_bias(col), 0, observed);
      end
      // A second job can reuse word 8. Seed it to test padding is explicitly cleared.
      host(1, 8, 32'hffffffff, 0, observed);
      start_job();
      @(negedge clk);
      if (host_req_ready) $fatal(1, "Host had SRAM access during job");
      while (!job_done && !job_error) @(negedge clk);
      if (job_error || job_busy || class_valid !== classify)
        $fatal(1, "Job %0d did not finish cleanly", id);
      $display("POST_JOB %0d %0d %0d", id, class_valid, class_index);
      words = m * ((n + 32/bits - 1) / (32/bits));
      for (word_index = 0; word_index < words; word_index = word_index + 1) begin
        host(0, 8+word_index, 0, 0, observed);
        $display("POST_WORD %0d %0d %08x", id, word_index, observed);
      end
    end
  endtask

  initial begin : run
    reg [31:0] unused;
    integer previous_reads;
    repeat (4) @(negedge clk);
    rst_n = 1;
    host(0, 0, 0, 1, unused);
    run_case(0, 1, 9, 1, 8, 3, 3, 1, 1, 1);
    run_case(1, 5, 9, 5, 4, 13, 5, 1, 0, 0);
    run_case(2, 2, 5, 3, 16, 65535, 5, 1, 0, 0);
    run_case(3, 248, 1, 1, 8, 1, 2, 0, 0, 0);
    run_case(4, 1, 5, 1, 8, 1, 0, 0, 0, 1);
    previous_reads = request_count;
    job_m = 249; job_n = 1; job_k = 1; job_bias = 0; job_argmax = 0;
    start_job();
    while (!job_done && !job_error) @(negedge clk);
    if (!job_error || job_done || request_count != previous_reads || class_valid)
      $fatal(1, "Capacity error must be reported before any DMA request");
    job_m = 248; job_bias = 1;
    start_job();
    while (!job_done && !job_error) @(negedge clk);
    if (!job_error || job_done || request_count != previous_reads)
      $fatal(1, "Output and bias must fit together");
    job_m = 2; job_argmax = 1; job_bias = 0;
    start_job();
    while (!job_done && !job_error) @(negedge clk);
    if (!job_error || job_done || request_count != previous_reads)
      $fatal(1, "Argmax requires a single row");
    inject_mem_error = 1;
    job_m = 1; job_n = 1; job_argmax = 1;
    start_job();
    while (!job_done && !job_error) @(negedge clk);
    if (!job_error || job_done || class_valid)
      $fatal(1, "GEMM error did not propagate");
    inject_mem_error = 0;
    run_case(0, 1, 9, 1, 8, 3, 3, 1, 1, 1);
    $display("MORPHCORE_POST_RTL_PASSED");
    $finish;
  end
  initial begin
    #3000000 $fatal(1, "Post-processing integration timeout, scenario=%0d post=%0d GEMM=%0d host req/rsp=%b/%b",
                    scenario, dut.state_q, dut.u_gemm.u_scheduler.state_q,
                    host_req_valid, host_rsp_valid);
  end
endmodule
