module tb_morphcore_npu_subsystem;
  localparam logic [31:0] RAM = 32'h1000_0000;
  localparam logic [31:0] DMA = 32'h3000_0000;
  localparam logic [31:0] NPU = 32'h4000_0000;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  logic req_valid = 0, req_write = 0, rsp_ready = 0;
  logic [31:0] req_addr = 0, req_wdata = 0;
  logic [3:0] req_wstrb = 0;
  wire req_ready, rsp_valid, rsp_error;
  wire [31:0] rsp_rdata;
  morphcore_npu_subsystem dut (.*);

  // Internal requests align the contention stimulus and count coverage.
  // Every transaction and result check still goes through the host port.
  int ram_conflicts = 0, npu_conflicts = 0;
  always @(posedge clk) if (rst_n) begin
    if (dut.host_ram_req && dut.dma_rd_req_valid) ram_conflicts++;
    if (dut.host_npu_req && dut.dma_wr_req_valid) npu_conflicts++;
  end

  task automatic access(
    input logic write_en, input logic [31:0] addr, data,
    input logic [3:0] strobe, input logic want_error,
    input int stall_cycles, output logic [31:0] observed
  );
    @(negedge clk);
    req_valid = 1;
    req_write = write_en;
    req_addr = addr;
    req_wdata = data;
    req_wstrb = strobe;
    do @(posedge clk); while (req_ready !== 1'b1);
    @(negedge clk);
    req_valid = 0;
    while (rsp_valid !== 1'b1) @(negedge clk);
    observed = rsp_rdata;
    if (rsp_error !== want_error)
      $fatal(1, "Host addr=%h write=%b expected error=%b got %b", addr, write_en, want_error, rsp_error);
    repeat (stall_cycles) begin
      @(negedge clk);
      if (req_ready !== 1'b0 || rsp_valid !== 1'b1 ||
          rsp_error !== want_error || rsp_rdata !== observed)
        $fatal(1, "Response changed under host backpressure at %h", addr);
    end
    rsp_ready = 1;
    @(posedge clk);
    @(negedge clk);
    rsp_ready = 0;
    if (rsp_valid !== 1'b0) $fatal(1, "Duplicate host response");
  endtask

  task automatic write_word(input logic [31:0] addr, data, input logic [3:0] mask,
                            input bit want_error);
    logic [31:0] unused_data;
    access(1, addr, data, mask, want_error, 0, unused_data);
  endtask

  task automatic expect_read(input logic [31:0] addr, expected, input int hold_cycles);
    logic [31:0] observed;
    access(0, addr, 0, 0, 0, hold_cycles, observed);
    if (observed !== expected)
      $fatal(1, "Read addr=%h got=%h expected=%h", addr, observed, expected);
  endtask

  task automatic start_copy(input logic [31:0] src, dst, word_count);
    write_word(DMA, src, 4'hf, 0);
    write_word(DMA + 4, dst, 4'hf, 0);
    write_word(DMA + 8, word_count, 4'hf, 0);
    write_word(DMA + 12, 1, 4'h1, 0);
  endtask

  task automatic wait_copy(input logic [31:0] expected);
    logic [31:0] status_word;
    do access(0, DMA + 16, 0, 0, 0, 0, status_word); while (status_word[0] === 1'b1);
    if (status_word !== expected) $fatal(1, "DMA STATUS=%h expected=%h", status_word, expected);
    $display("MORPHCORE_SUBSYSTEM_DMA_STATUS=%08h", status_word);
  endtask

  task automatic run_tile(input int job);
    logic [31:0] observed;
    write_word(NPU + 'h10, 1, 4'h1, 0);
    do access(0, NPU + 'h14, 0, 0, 0, 0, observed); while (observed[0] === 1'b1);
    if (observed !== 32'h2) $fatal(1, "NPU STATUS=%h", observed);
    for (int lane = 0; lane < 16; lane++) begin
      access(0, NPU + 'h40 + 4*lane, 0, 0, 0, lane == 0 ? 3 : 0, observed);
      $display("MORPHCORE_MMIO_RESULT %0d %0d %08h", job, lane, observed);
    end
  endtask

  logic [31:0] unused_data;
  initial begin
    repeat (2) @(negedge clk);
    if ({req_ready,rsp_valid} !== 2'b00) $fatal(1, "Host active during reset");
    rst_n = 1;
    expect_read(DMA + 16, 0, 0);
    expect_read(NPU + 'h14, 0, 0);
    access(0, 32'h2000_0000, 0, 0, 1, 2, unused_data);
    access(0, RAM + 1, 0, 0, 1, 0, unused_data);
    write_word(DMA + 16, 0, 4'hf, 1);
    write_word(RAM, 32'hfc03fe01, 4'hf, 0);
    write_word(RAM + 4, 32'h08f90605, 4'hf, 0);
    write_word(RAM + 8, 32'h04ff02fd, 4'hf, 0);
    write_word(RAM + 12, 32'hfb0107fe, 4'hf, 0);
    write_word(RAM + 32, 32'h55aa5aa5, 4'hf, 0);

    start_copy(RAM, NPU, 4);
    // CPU requests hit the same targets as the DMA. Hold the CPU response to
    // exercise response ownership with a DMA request waiting behind it.
    wait (dut.dma_rd_req_valid === 1'b1);
    expect_read(RAM + 32, 32'h55aa5aa5, 4);
    wait (dut.dma_wr_req_valid === 1'b1);
    expect_read(NPU + 'h14, 0, 4);
    wait_copy(2);
    run_tile(0);

    // DMA writes can target operand words, and attempts to start the NPU are rejected.
    // The source low bit is 1, so blindly forwarding this write would start a job.
    start_copy(RAM, NPU + 'h10, 1);
    wait_copy(4);
    expect_read(NPU + 'h14, 2, 0);
    start_copy(RAM + 'h40, NPU, 1);
    wait_copy(4);

    write_word(RAM, 32'h80, 4'h1, 0);
    expect_read(RAM, 32'hfc03fe80, 0);
    start_copy(RAM, NPU, 4);
    wait_copy(2);
    run_tile(1);
    if (ram_conflicts == 0 || npu_conflicts == 0)
      $fatal(1, "Expected arbitration on both ports, saw RAM=%0d NPU=%0d",
             ram_conflicts, npu_conflicts);
    $display("MORPHCORE_SUBSYSTEM_CONTENTION RAM=%0d NPU=%0d", ram_conflicts, npu_conflicts);
    $display("MORPHCORE_SUBSYSTEM_RTL_PASSED");
    $display("MORPHCORE_MMIO_RTL_PASSED");
    $finish;
  end
  initial begin
    repeat (1200) @(posedge clk);
    $fatal(1, "Subsystem integration timeout");
  end
endmodule
