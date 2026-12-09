module tb_morphcore_sram_dma;
  localparam logic [31:0] SOURCE = 32'h100;
  localparam logic [31:0] CONTROL = 32'h10, STATUS = 32'h14, RESULTS = 32'h40;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  int cycle = 0;
  always @(posedge clk) if (rst_n) cycle <= cycle + 1;

  logic start_valid = 0;
  logic [31:0] cfg_src_addr = 0, cfg_dst_addr = 0, cfg_word_count = 0;
  wire start_ready, busy, done, error;
  wire rd_req_valid, rd_req_ready, rd_rsp_ready;
  wire [31:0] rd_req_addr;
  logic rd_rsp_valid = 0, rd_rsp_error = 0;
  logic [31:0] rd_rsp_data = 0;
  wire wr_req_valid, wr_req_ready, wr_rsp_valid, wr_rsp_ready, wr_rsp_error;
  wire [31:0] wr_req_addr, wr_req_data;
  wire [3:0] wr_req_strb;
  morphcore_dma u_dma (.*);

  // The source refuses some requests and takes three clocks to return a word.
  logic [31:0] source_words [0:3];
  int read_delay = 0;
  assign rd_req_ready = rst_n && read_delay == 0 && !rd_rsp_valid && cycle % 4 == 0;
  wire source_hit = rd_req_addr >= SOURCE && rd_req_addr < SOURCE + 16;
  always @(posedge clk) if (rst_n) begin
    if (rd_req_valid && rd_req_ready) begin
      read_delay <= 3;
      rd_rsp_error <= !source_hit;
      rd_rsp_data <= source_hit ? source_words[rd_req_addr[3:2]] : 32'b0;
    end else if (read_delay != 0) begin
      read_delay <= read_delay - 1;
      if (read_delay == 1) rd_rsp_valid <= 1;
    end
    if (rd_rsp_valid && rd_rsp_ready) rd_rsp_valid <= 0;
  end

  // The testbench grants the DMA exclusive access while it is copying.
  // Deliberately stall both the write request and the write acknowledgement.
  logic dma_owns_port = 0;
  logic host_valid = 0, host_write = 0, host_rsp_ready = 0;
  logic [31:0] host_addr = 0, host_data = 0;
  wire npu_req_ready, npu_rsp_valid, npu_rsp_error;
  wire [31:0] npu_rsp_data;
  wire allow_write_req = cycle % 4 == 2;
  wire allow_write_rsp = cycle % 4 == 1;
  assign wr_req_ready = dma_owns_port && allow_write_req && npu_req_ready;
  assign wr_rsp_valid = dma_owns_port && allow_write_rsp && npu_rsp_valid;
  assign wr_rsp_error = npu_rsp_error;

  morphcore_sram_mmio u_npu (
    .clk(clk), .rst_n(rst_n),
    .req_valid(dma_owns_port ? wr_req_valid && allow_write_req : host_valid),
    .req_ready(npu_req_ready),
    .req_write(dma_owns_port ? 1'b1 : host_write),
    .req_addr(dma_owns_port ? wr_req_addr : host_addr),
    .req_wdata(dma_owns_port ? wr_req_data : host_data),
    .req_wstrb(dma_owns_port ? wr_req_strb : 4'hf),
    .rsp_valid(npu_rsp_valid),
    .rsp_ready(dma_owns_port ? wr_rsp_ready && allow_write_rsp : host_rsp_ready),
    .rsp_rdata(npu_rsp_data), .rsp_error(npu_rsp_error)
  );

  int copy_reads = 0, copy_writes = 0, copy_acks = 0;
  int write_request_stalls = 0, write_response_stalls = 0, read_request_stalls = 0;
  bit check_payload = 0;
  always @(posedge clk) if (rst_n && dma_owns_port) begin
    if (rd_req_valid && !rd_req_ready) read_request_stalls++;
    if (wr_req_valid && !wr_req_ready) write_request_stalls++;
    if (npu_rsp_valid && !wr_rsp_valid) write_response_stalls++;

    if (rd_req_valid && rd_req_ready) begin
      if (copy_reads != copy_acks || (check_payload && rd_req_addr !== SOURCE + 4*copy_reads))
        $fatal(1, "Read advanced before write acknowledgement or used wrong source address");
      copy_reads++;
    end
    if (wr_req_valid && wr_req_ready) begin
      if (copy_reads != copy_writes + 1 || wr_req_strb !== 4'hf)
        $fatal(1, "Write without its source read or incorrect byte strobes");
      if (check_payload && (copy_writes >= 4 || wr_req_addr !== 4*copy_writes ||
                            wr_req_data !== source_words[copy_writes]))
        $fatal(1, "DMA write %0d addr=%h data=%h", copy_writes, wr_req_addr, wr_req_data);
      copy_writes++;
    end
    if (wr_rsp_valid && wr_rsp_ready) copy_acks++;
  end

  task automatic copy(
    input logic [31:0] src, dst, words,
    input bit want_error, check_data,
    input int want_reads, want_writes
  );
    @(negedge clk);
    dma_owns_port = 1;
    check_payload = check_data;
    copy_reads = 0;
    copy_writes = 0;
    copy_acks = 0;
    cfg_src_addr = src;
    cfg_dst_addr = dst;
    cfg_word_count = words;
    start_valid = 1;
    if (!start_ready) $fatal(1, "DMA is not ready for the next command");
    @(posedge clk);
    @(negedge clk);
    start_valid = 0;
    // A running transaction must use the parameters latched at start.
    cfg_src_addr = 0;
    cfg_dst_addr = 0;
    cfg_word_count = 0;
    while (busy) begin
      if (start_ready || done || error) $fatal(1, "Invalid status while DMA is busy");
      @(negedge clk);
    end
    if ({done,error} !== {(!want_error),want_error})
      $fatal(1, "Wrong terminal status src=%h dst=%h done=%b error=%b", src, dst, done, error);
    repeat (4) @(negedge clk);
    if ({done,error} !== {(!want_error),want_error} ||
        copy_reads != want_reads || copy_writes != want_writes || copy_acks != want_writes)
      $fatal(1, "DMA continued after finishing, or counts wrong: rd=%0d wr=%0d ack=%0d",
             copy_reads, copy_writes, copy_acks);
    $display("MORPHCORE_DMA_TRANSFER src=%h dst=%h read=%0d write=%0d done=%b error=%b",
             src, dst, copy_reads, copy_writes, done, error);
    dma_owns_port = 0;
  endtask

  task automatic host_access(input logic write_en,
    input logic [31:0] addr, data, output logic [31:0] observed);
    @(negedge clk);
    host_valid = 1;
    host_write = write_en;
    host_addr = addr;
    host_data = data;
    do @(posedge clk); while (!npu_req_ready);
    @(negedge clk);
    host_valid = 0;
    while (!npu_rsp_valid) @(negedge clk);
    if (npu_rsp_error !== 1'b0) $fatal(1, "Host access failed at %h", addr);
    observed = npu_rsp_data;
    host_rsp_ready = 1;
    @(posedge clk);
    @(negedge clk);
    host_rsp_ready = 0;
  endtask

  task automatic check_tile(input int job);
    logic [31:0] result_word;
    host_access(1, CONTROL, 1, result_word);
    do host_access(0, STATUS, 0, result_word); while (result_word[0]);
    if (result_word !== 32'h2) $fatal(1, "NPU DONE was not set");
    for (int lane = 0; lane < 16; lane++) begin
      host_access(0, RESULTS + 4*lane, 0, result_word);
      $display("MORPHCORE_MMIO_RESULT %0d %0d %08h", job, lane, result_word);
    end
  endtask

  initial begin
    source_words[0] = 32'hfc03fe01;
    source_words[1] = 32'h08f90605;
    source_words[2] = 32'h04ff02fd;
    source_words[3] = 32'hfb0107fe;
    repeat (2) @(negedge clk);
    if ({start_ready,busy,done,error} !== 4'b0000) $fatal(1, "DMA active during reset");
    rst_n = 1;

    copy(SOURCE, 0, 4, 0, 1, 4, 4);
    check_tile(0);
    copy(SOURCE, 32'h18, 2, 1, 0, 1, 1); // NPU rejects this destination.
    copy(SOURCE + 16, 0, 2, 1, 0, 1, 0); // Source rejects this address.
    copy(SOURCE + 1, 0, 1, 1, 0, 0, 0);  // Unaligned command.
    copy(SOURCE, 0, 0, 1, 0, 0, 0);
    copy(32'hffff_fffc, 0, 2, 1, 0, 0, 0); // Source address would wrap.
    copy(SOURCE, 32'hffff_fffc, 2, 1, 0, 0, 0); // Destination would wrap.

    source_words[0][7:0] = 8'h80;
    copy(SOURCE, 0, 4, 0, 1, 4, 4); // A new command clears the prior error.
    check_tile(1);
    if (read_request_stalls == 0 || write_request_stalls == 0 || write_response_stalls == 0)
      $fatal(1, "Test failed to actually stall all three handshakes");
    $display("MORPHCORE_DMA_STALLS read_request=%0d write_request=%0d write_response=%0d",
             read_request_stalls, write_request_stalls, write_response_stalls);
    $display("MORPHCORE_DMA_RTL_PASSED");
    $display("MORPHCORE_MMIO_RTL_PASSED");
    $finish;
  end
  initial begin
    repeat (1500) @(posedge clk);
    $fatal(1, "DMA integration timeout");
  end
endmodule
