module tb_morphcore_npu_scheduled;
  timeunit 1ns;
  timeprecision 1ps;
  localparam logic [31:0] RAM = 32'h1000_0000, SRC = RAM + 16;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  logic req_valid = 0, req_write = 0, rsp_ready = 0;
  logic [31:0] req_addr = 0, req_wdata = 0;
  logic [3:0] req_wstrb = 0;
  wire req_ready, rsp_valid, rsp_error;
  wire [31:0] rsp_rdata;
  logic job_valid = 0;
  logic [31:0] job_src_addr = 0;
  wire job_ready, job_busy, job_done, job_error;
  wire result_valid, result_tile;
  logic result_ready = 0;
  wire [3:0] result_lane;
  wire [31:0] result_data;
  morphcore_npu_scheduled dut (.*);

  wire dma_busy = dut.u_subsystem.dma_busy;
  wire npu_busy = dut.u_subsystem.u_npu.busy_q;
  int cycles = 0, outputs = 0, overlap_cycles = 0, stalls = 0, writes_during_compute = 0;
  logic held = 0;
  logic [36:0] held_result;
  always @(negedge clk)
    result_ready <= rst_n && (cycles % 5 >= 2);
  always @(posedge clk) if (rst_n) begin
    cycles++;
    if (dma_busy && npu_busy) overlap_cycles++;
    if (dma_busy && npu_busy && dut.u_subsystem.u_npu.u_npu.write_fire &&
        dut.u_subsystem.u_npu.u_npu.mem_wr_addr[2]) writes_during_compute++;
    if (held && (!result_valid || {result_tile,result_lane,result_data} !== held_result))
      $fatal(1, "Result changed under backpressure");
    held = result_valid && !result_ready;
    if (held) begin
      held_result = {result_tile,result_lane,result_data};
      stalls++;
    end
    if (result_valid && result_ready) begin
      if (outputs >= 32 || result_tile !== (outputs >= 16) ||
          result_lane !== 4'(outputs % 16) || $isunknown(result_data))
        $fatal(1, "Unexpected result token %0d, tile=%b lane=%d", outputs, result_tile, result_lane);
      $display("MORPHCORE_SCHEDULED_RESULT %0d %0d %08h", result_tile, result_lane, result_data);
      outputs++;
    end
  end

  task automatic write_ram(input logic [31:0] address, value);
    @(negedge clk);
    req_valid = 1;
    req_write = 1;
    req_addr = address;
    req_wdata = value;
    req_wstrb = 4'hf;
    do @(posedge clk); while (req_ready !== 1'b1);
    @(negedge clk);
    req_valid = 0;
    while (rsp_valid !== 1'b1) @(negedge clk);
    if (rsp_error !== 1'b0) $fatal(1, "RAM preload failed");
    rsp_ready = 1;
    @(posedge clk);
    @(negedge clk);
    rsp_ready = 0;
  endtask

  task automatic submit(input logic [31:0] source);
    @(negedge clk);
    job_valid = 1;
    job_src_addr = source;
    do @(posedge clk); while (job_ready !== 1'b1);
    @(negedge clk);
    job_valid = 0;
    job_src_addr = 0;
  endtask

  string waveform;
  initial if ($value$plusargs("vcd=%s", waveform)) begin
    $dumpfile(waveform);
    $dumpvars(0, clk, rst_n, job_valid, job_ready, job_busy, job_done, job_error,
             dma_busy, npu_busy, result_valid, result_ready, result_tile,
             result_lane, result_data, overlap_cycles, writes_during_compute);
  end

  initial begin
    repeat (2) @(negedge clk);
    if ({job_ready,req_ready,result_valid} !== 3'b000) $fatal(1, "Interface active in reset");
    rst_n = 1;
    submit(RAM + 36);
    if ({job_busy, job_done, job_error} !== 3'b001)
      $fatal(1, "Out-of-range task was not rejected");
    write_ram(SRC,      32'hfc03fe01);
    write_ram(SRC + 4,  32'h08f90605);
    write_ram(SRC + 8,  32'h04ff02fd);
    write_ram(SRC + 12, 32'hfb0107fe);
    write_ram(SRC + 16, 32'hfc03fe01);
    write_ram(SRC + 20, 32'hf80209fa);
    write_ram(SRC + 24, 32'h04ff02fd);
    write_ram(SRC + 28, 32'h0afdf904);

    submit(SRC);
    if (!job_busy || job_error || job_done) $fatal(1, "Valid job did not start");
    do @(negedge clk); while (job_busy);
    if ({job_done,job_error} !== 2'b10 || outputs != 32)
      $fatal(1, "Expected one complete 32-word job, outputs=%0d", outputs);
    if (overlap_cycles == 0 || writes_during_compute == 0 || stalls == 0)
      $fatal(1, "Missing actual overlap or result backpressure in test");
    repeat (3) @(negedge clk);
    if (outputs != 32 || result_valid || !job_done) $fatal(1, "Unexpected extra output");
    $display("MORPHCORE_SCHEDULED_OVERLAP cycles=%0d writes_during_compute=%0d stalls=%0d",
             overlap_cycles, writes_during_compute, stalls);
    $display("MORPHCORE_SCHEDULED_RTL_PASSED");
    $finish;
  end

  initial begin
    repeat (1500) @(posedge clk);
    $fatal(1, "Scheduler end-to-end timeout");
  end
endmodule
