module tb_morphcore_npu_pingpong;
  timeunit 1ns;
  timeprecision 1ps;
  localparam logic [31:0] RAM = 32'h1000_0000;
  localparam logic [31:0] DMA = 32'h3000_0000;
  localparam logic [31:0] NPU = 32'h4000_0000;
  localparam logic [31:0] BANK1 = NPU + 32'h20;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  logic req_valid = 0, req_write = 0, rsp_ready = 0;
  logic [31:0] req_addr = 0, req_wdata = 0;
  logic [3:0] req_wstrb = 0;
  wire req_ready, rsp_valid, rsp_error;
  wire [31:0] rsp_rdata;
  morphcore_npu_subsystem #(.DOUBLE_BUFFER(1'b1)) dut (.*);

  always @(posedge clk) if (rst_n && dut.u_npu.u_npu.req_valid &&
                            dut.u_npu.u_npu.write_fire)
    $fatal(1, "SRAM read and write were granted on the same edge");

  wire dma_busy = dut.dma_busy;
  wire npu_busy = dut.u_npu.busy_q;
  wire sram_read_grant = dut.u_npu.u_npu.req_valid;
  wire sram_write_grant = dut.u_npu.u_npu.write_fire;
  wire [7:0] sram_write_addr = dut.u_npu.u_npu.mem_wr_addr;
  bit measure = 0;
  int overlap_cycles = 0, overlapped_writes = 0, bank1_writes = 0;
  always @(posedge clk) if (rst_n && measure) begin
    if (dma_busy && npu_busy)
      overlap_cycles++;
    if (sram_write_grant) begin
      if (!sram_write_addr[2]) $fatal(1, "Expected writes only to bank 1");
      bank1_writes++;
      if (npu_busy) overlapped_writes++;
    end
  end

  task automatic access(input logic write_en,
    input logic [31:0] addr, data, input bit want_error, output logic [31:0] observed);
    @(negedge clk);
    req_valid = 1;
    req_write = write_en;
    req_addr = addr;
    req_wdata = data;
    req_wstrb = write_en ? 4'hf : 4'h0;
    do @(posedge clk); while (req_ready !== 1'b1);
    @(negedge clk);
    req_valid = 0;
    while (rsp_valid !== 1'b1) @(negedge clk);
    if (rsp_error !== want_error)
      $fatal(1, "Host addr=%h expected error=%b got %b", addr, want_error, rsp_error);
    observed = rsp_rdata;
    rsp_ready = 1;
    @(posedge clk);
    @(negedge clk);
    rsp_ready = 0;
  endtask

  task automatic write_word(input logic [31:0] addr, data, input bit want_error);
    logic [31:0] unused_data;
    access(1, addr, data, want_error, unused_data);
  endtask

  task automatic configure_dma(input logic [31:0] src, dst);
    write_word(DMA, src, 0);
    write_word(DMA + 4, dst, 0);
    write_word(DMA + 8, 4, 0);
  endtask

  task automatic wait_done(input logic [31:0] addr);
    logic [31:0] status_word;
    do access(0, addr, 0, 0, status_word); while (status_word[0] === 1'b1);
    if (status_word !== 32'h2) $fatal(1, "addr=%h STATUS=%h", addr, status_word);
  endtask

  task automatic read_tile(input int job);
    logic [31:0] observed;
    wait_done(NPU + 'h14);
    for (int lane = 0; lane < 16; lane++) begin
      access(0, NPU + 'h40 + 4*lane, 0, 0, observed);
      $display("MORPHCORE_MMIO_RESULT %0d %0d %08h", job, lane, observed);
    end
  endtask

  int sram_port_stalls = 0;
  always @(posedge clk)
    if (rst_n && npu_busy && req_valid && req_write && req_addr == NPU &&
        sram_read_grant && !req_ready)
      sram_port_stalls++;

  string waveform;
  initial if ($value$plusargs("vcd=%s", waveform)) begin
    $dumpfile(waveform);
    $dumpvars(0, clk, rst_n, req_valid, req_ready, req_addr, rsp_valid, rsp_ready,
              measure, dma_busy, npu_busy, sram_read_grant, sram_write_grant,
              sram_write_addr, overlap_cycles, overlapped_writes, sram_port_stalls);
  end

  initial begin
    repeat (2) @(negedge clk);
    rst_n = 1;
    write_word(RAM,      32'hfc03fe01, 0);
    write_word(RAM + 4,  32'h08f90605, 0);
    write_word(RAM + 8,  32'h04ff02fd, 0);
    write_word(RAM + 12, 32'hfb0107fe, 0);
    write_word(RAM + 16, 32'hfc03fe80, 0);
    write_word(RAM + 20, 32'h08f90605, 0);
    write_word(RAM + 24, 32'h04ff02fd, 0);
    write_word(RAM + 28, 32'hfb0107fe, 0);
    configure_dma(RAM, NPU);
    write_word(DMA + 12, 1, 0);
    wait_done(DMA + 16);

    configure_dma(RAM + 16, BANK1);
    measure = 1;
    write_word(NPU + 'h10, 1, 0); // START=1, BANK=0.
    write_word(NPU, 32'h0, 1);    // The bank in use is protected.
    write_word(DMA + 12, 1, 0);  // Bank 1 can now be filled during the calculation.
    read_tile(0);
    wait_done(DMA + 16);
    measure = 0;
    if (overlap_cycles == 0 || overlapped_writes == 0 || bank1_writes != 4)
      $fatal(1, "Expected real overlap and exactly four bank-1 writes");
    $display("MORPHCORE_PINGPONG_OVERLAP cycles=%0d writes_during_compute=%0d writes_total=%0d",
             overlap_cycles, overlapped_writes, bank1_writes);

    write_word(NPU + 'h10, 3, 0); // START=1, BANK=1.
    // Force an inactive-bank write to arrive on a feeder-read edge.
    wait (sram_read_grant === 1'b1);
    write_word(NPU, 32'h0, 0);
    write_word(BANK1, 32'h0, 1); // Bank 1 is now the active bank.
    read_tile(1);
    if (sram_port_stalls == 0) $fatal(1, "Expected contending write to wait for SRAM read");
    $display("MORPHCORE_PINGPONG_SRAM_READ_PRIORITY stalls=%0d", sram_port_stalls);
    $display("MORPHCORE_PINGPONG_RTL_PASSED");
    $display("MORPHCORE_MMIO_RTL_PASSED");
    $finish;
  end
  initial begin
    repeat (1200) @(posedge clk);
    $fatal(1, "Ping-pong test timeout");
  end
endmodule
