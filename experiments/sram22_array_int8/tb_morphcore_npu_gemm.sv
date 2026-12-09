module tb_morphcore_npu_gemm;
  timeunit 1ns;
  timeprecision 1ps;
  localparam logic [31:0] A_BASE = 32'h1000_0040, B_BASE = 32'h2000_0080;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  logic job_valid = 0;
  wire job_ready, job_busy, job_done, job_error;
  logic [10:0] job_m = 0, job_n = 0;
  logic [9:0] job_k = 0;
  wire [31:0] job_a_base = A_BASE, job_b_base = B_BASE;
  wire mem_req_valid, mem_rsp_ready, result_valid;
  wire [31:0] mem_req_addr;
  logic mem_rsp_valid = 0;
  wire mem_rsp_error = 0;
  logic [31:0] mem_rsp_data = 0;
  logic result_ready = 0;
  wire [10:0] result_row, result_col;
  wire signed [47:0] result_data;
  int cycle = 0, delay_q = 0, test_id = 0, m = 0, n = 0, k = 0;
  int reads = 0, outputs = 0, overlaps = 0, stalls = 0;
  wire mem_req_ready = rst_n && !mem_rsp_valid && delay_q == 0 && (cycle % 4 != 0);
  morphcore_npu_gemm dut (.*);

  function automatic int a_value(input int id, row, term_index);
    if (id == 2) return -128;
    if (id == 0 && row == 0) return term_index < 2 ? 127 : -127;
    return (row*13 + term_index*7 + id*3) % 31 - 15;
  endfunction

  function automatic int b_value(input int id, term_index, col);
    if (id == 2 && col == 0) return -128;
    if (id == 0 && col == 0) return 7;
    return (col*11 + term_index*5 + id*7) % 29 - 14;
  endfunction

  function automatic [31:0] memory_word(input logic [31:0] address);
    int offset, tile, term_index;
    bit is_a;
    is_a = address[31:28] == 4'h1;
    offset = (address - (is_a ? A_BASE : B_BASE)) / 4;
    tile = offset / k;
    term_index = offset % k;
    memory_word = '0;
    for (int lane = 0; lane < 4; lane++) begin
      // Edge bytes are deliberately nonzero so the DUT must own tail handling.
      if (is_a)
        memory_word[8*lane+:8] = 8'(4*tile+lane < m ? a_value(test_id, 4*tile+lane, term_index) : -113);
      else
        memory_word[8*lane+:8] = 8'(4*tile+lane < n ? b_value(test_id, term_index, 4*tile+lane) : 109);
    end
  endfunction

  always @(posedge clk) if (rst_n) begin
    cycle <= cycle + 1;
    if (mem_req_valid && mem_req_ready) begin
      if ((mem_req_addr[1:0] !== 0) ||
          !((mem_req_addr >= A_BASE && mem_req_addr < A_BASE + 4*((m+3)/4)*k) ||
            (mem_req_addr >= B_BASE && mem_req_addr < B_BASE + 4*((n+3)/4)*k)))
        $fatal(1, "Invalid matrix address %h in job %0d", mem_req_addr, test_id);
      mem_rsp_data <= memory_word(mem_req_addr);
      reads++;
      delay_q <= 2;
    end else if (delay_q != 0) begin
      delay_q <= delay_q - 1;
      if (delay_q == 1) mem_rsp_valid <= 1;
    end
    if (mem_rsp_valid && mem_rsp_ready) mem_rsp_valid <= 0;
  end

  logic held = 0;
  logic [69:0] held_result;
  wire dma_busy = dut.u_core.dma_busy;
  wire array_busy = dut.u_core.u_npu.busy_q;
  always @(negedge clk) result_ready <= rst_n && cycle % 5 >= 2;
  always @(posedge clk) if (rst_n) begin
    if (dma_busy && array_busy) overlaps++;
    if (held && (!result_valid || held_result !== {result_row,result_col,result_data}))
      $fatal(1, "Result changed under backpressure");
    held = result_valid && !result_ready;
    if (held) begin
      held_result = {result_row,result_col,result_data};
      stalls++;
    end
    if (result_valid && result_ready) begin
      if (result_row >= m || result_col >= n || $isunknown(result_data))
        $fatal(1, "Out-of-range or unknown result");
      $display("MORPHCORE_GEMM_RESULT %0d %0d %0d %012h", test_id, result_row, result_col, result_data);
      outputs++;
    end
  end

  task automatic submit(input int rows, columns, inner);
    @(negedge clk);
    job_m = 11'(rows);
    job_n = 11'(columns);
    job_k = 10'(inner);
    job_valid = 1;
    do @(posedge clk); while (job_ready !== 1'b1);
    @(negedge clk);
    job_valid = 0;
    job_m = 0;
    job_n = 0;
    job_k = 0;
  endtask

  task automatic run_job(input int id, rows, columns, inner);
    @(negedge clk);
    test_id = id;
    m = rows;
    n = columns;
    k = inner;
    reads = 0;
    outputs = 0;
    overlaps = 0;
    stalls = 0;
    submit(rows, columns, inner);
    if (!job_busy || job_done || job_error) $fatal(1, "Job did not launch");
    do @(negedge clk); while (job_busy);
    if (!job_done || job_error || outputs != m*n ||
        reads != 2*k*((m+3)/4)*((n+3)/4) || (k > 2 && overlaps == 0) || stalls == 0)
      $fatal(1, "Job %0d failed: done=%b error=%b outputs=%0d reads=%0d overlap=%0d stalls=%0d",
             test_id, job_done, job_error, outputs, reads, overlaps, stalls);
    $display("MORPHCORE_GEMM_STATS %0d outputs=%0d reads=%0d overlap=%0d stalls=%0d",
             test_id, outputs, reads, overlaps, stalls);
  endtask

  string wave;
  bit dump_wave;
  initial begin
    dump_wave = $value$plusargs("vcd=%s", wave);
    if (dump_wave) begin
      $dumpfile(wave);
      $dumpvars(0, clk, job_valid, job_ready, job_busy, job_done, job_error,
               dma_busy, array_busy, mem_req_valid, mem_req_ready, mem_req_addr,
               mem_rsp_valid, mem_rsp_ready, result_valid, result_ready, result_row, result_col);
    end
    repeat (2) @(negedge clk);
    rst_n = 1;
    submit(4, 4, 0);
    if ({job_busy,job_done,job_error} !== 3'b001 || reads != 0)
      $fatal(1, "Invalid K was not rejected");
    run_job(0, 4, 4, 4);
    run_job(1, 5, 6, 5);
    if (dump_wave) $dumpoff;
    run_job(2, 1, 32, 784);
    run_job(3, 2, 3, 1);
    $display("MORPHCORE_GEMM_RTL_PASSED");
    $finish;
  end

  initial begin
    repeat (900000) @(posedge clk);
    $fatal(1, "GEMM scheduler timeout");
  end
endmodule
