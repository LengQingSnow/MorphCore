module morphcore_npu_gemm_core #(parameter bit SCRATCH_PORT = 1'b0) (
  input  wire        clk, rst_n,
  input  wire        job_valid,
  output wire        job_ready, job_busy,
  input  wire [10:0] job_m, job_n,
  input  wire [9:0]  job_k,
  input  wire [31:0] job_a_base, job_b_base,
  output wire        job_done, job_error,

  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready,

  output wire        result_valid,
  input  wire        result_ready,
  output wire [10:0] result_row, result_col,
  output wire [47:0] result_data, // Two's-complement bits from the signed accumulator.

  input  wire        scratch_req_valid, scratch_req_write,
  input  wire [7:0]  scratch_req_word,
  input  wire [31:0] scratch_req_data,
  input  wire [3:0]  scratch_req_strb,
  output wire        scratch_req_ready,
  output wire        scratch_rsp_valid,
  output wire [31:0] scratch_rsp_data,
  input  wire        scratch_rsp_ready,
  output wire        scratch_rsp_error
);
  wire dma_start, dma_ready, dma_busy, dma_done, dma_error, load_bank, load_tail;
  wire [32:0] load_a0, load_a1, load_b0, load_b1;
  wire [3:0] row_mask, col_mask;
  wire ctrl_req_valid, ctrl_req_ready, ctrl_req_write;
  wire ctrl_rsp_valid, ctrl_rsp_ready, npu_rsp_error;
  wire [31:0] ctrl_req_addr, ctrl_req_data, npu_rsp_data;
  wire rd_req_valid, rd_req_ready, rd_rsp_valid, rd_rsp_ready, rd_rsp_error;
  wire wr_req_valid, wr_req_ready, wr_rsp_valid, wr_rsp_ready;
  wire [31:0] rd_req_addr, wr_req_addr, wr_req_data;
  wire [3:0] wr_req_strb;
  logic [31:0] masked_data;
  logic read_pending_q, padding_q, overflow_q;
  logic [3:0] lanes_q;

  // The DMA's four source addresses index the generated A0/B0/A1/B1 addresses.
  // The external layout is tile-major with k increasing by one word.
  wire [32:0] address = rd_req_addr[3] ? (rd_req_addr[2] ? load_b1 : load_a1) :
                                       (rd_req_addr[2] ? load_b0 : load_a0);
  wire pad_term = load_tail && rd_req_addr[3];
  wire external_read = !pad_term && !address[32];
  assign mem_req_addr = address[31:0];
  assign mem_req_valid = rd_req_valid && !read_pending_q && external_read;
  assign rd_req_ready = rst_n && !read_pending_q && (!external_read || mem_req_ready);
  assign mem_rsp_ready = read_pending_q && !padding_q && !overflow_q && rd_rsp_ready;
  assign rd_rsp_valid = read_pending_q && (padding_q || overflow_q || mem_rsp_valid);
  assign rd_rsp_error = overflow_q || (!padding_q && mem_rsp_error);

  always_comb
    for (int lane = 0; lane < 4; lane++)
      masked_data[8*lane+:8] = !padding_q && lanes_q[lane] ? mem_rsp_data[8*lane+:8] : 8'b0;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      read_pending_q <= 1'b0;
      padding_q <= 1'b0;
      overflow_q <= 1'b0;
      lanes_q <= '0;
    end else if (rd_req_valid && rd_req_ready) begin
      read_pending_q <= 1'b1;
      padding_q <= pad_term;
      overflow_q <= !pad_term && address[32];
      lanes_q <= rd_req_addr[2] ? col_mask : row_mask;
    end else if (rd_rsp_valid && rd_rsp_ready)
      read_pending_q <= 1'b0;
  end

  morphcore_dma u_dma (
    .clk(clk), .rst_n(rst_n), .start_valid(dma_start), .start_ready(dma_ready),
    .cfg_src_addr(32'b0), .cfg_dst_addr(load_bank ? 32'h20 : 32'b0), .cfg_word_count(32'd4),
    .busy(dma_busy), .done(dma_done), .error(dma_error),
    .rd_req_valid(rd_req_valid), .rd_req_ready(rd_req_ready), .rd_req_addr(rd_req_addr),
    .rd_rsp_valid(rd_rsp_valid), .rd_rsp_ready(rd_rsp_ready), .rd_rsp_data(masked_data),
    .rd_rsp_error(rd_rsp_error),
    .wr_req_valid(wr_req_valid), .wr_req_ready(wr_req_ready), .wr_req_addr(wr_req_addr),
    .wr_req_data(wr_req_data), .wr_req_strb(wr_req_strb), .wr_rsp_valid(wr_rsp_valid),
    .wr_rsp_ready(wr_rsp_ready), .wr_rsp_error(npu_rsp_error)
  );

  // The NPU response is delivered to the requester that was granted the port.
  logic npu_pending_q, owner_dma_q, owner_scratch_q;
  wire scratch_selected = SCRATCH_PORT && !wr_req_valid && !ctrl_req_valid && scratch_req_valid;
  wire npu_req_valid = !npu_pending_q && (wr_req_valid || ctrl_req_valid || scratch_selected);
  wire npu_req_ready, npu_rsp_valid;
  wire npu_rsp_ready = npu_pending_q && (owner_dma_q ? wr_rsp_ready :
                                      owner_scratch_q ? scratch_rsp_ready : ctrl_rsp_ready);
  assign wr_req_ready = !npu_pending_q && npu_req_ready;
  assign ctrl_req_ready = wr_req_ready && !wr_req_valid;
  assign scratch_req_ready = SCRATCH_PORT && ctrl_req_ready && !ctrl_req_valid;
  assign wr_rsp_valid = npu_pending_q && owner_dma_q && npu_rsp_valid;
  assign ctrl_rsp_valid = npu_pending_q && !owner_dma_q && !owner_scratch_q && npu_rsp_valid;
  assign scratch_rsp_valid = npu_pending_q && owner_scratch_q && npu_rsp_valid;
  assign scratch_rsp_error = npu_rsp_error;
  assign scratch_rsp_data = npu_rsp_data;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      npu_pending_q <= 1'b0;
      owner_dma_q <= 1'b0;
      owner_scratch_q <= 1'b0;
    end else if (npu_req_valid && npu_req_ready) begin
      npu_pending_q <= 1'b1;
      owner_dma_q <= wr_req_valid;
      owner_scratch_q <= scratch_selected;
    end else if (npu_rsp_valid && npu_rsp_ready)
      npu_pending_q <= 1'b0;
  end

  morphcore_sram_mmio #(.DOUBLE_BUFFER(1'b1), .SCRATCH_PORT(SCRATCH_PORT)) u_npu (
    .clk(clk), .rst_n(rst_n),
    .req_valid(npu_req_valid), .req_ready(npu_req_ready),
    .req_write(wr_req_valid || (scratch_selected ? scratch_req_write : ctrl_req_write)),
    .req_addr(wr_req_valid ? wr_req_addr : scratch_selected ?
              {22'd1, scratch_req_word, 2'b00} : ctrl_req_addr),
    .req_wdata(wr_req_valid ? wr_req_data : scratch_selected ? scratch_req_data : ctrl_req_data),
    .req_wstrb(wr_req_valid ? wr_req_strb : scratch_selected ? scratch_req_strb : 4'hf),
    .rsp_valid(npu_rsp_valid), .rsp_ready(npu_rsp_ready),
    .rsp_rdata(npu_rsp_data), .rsp_error(npu_rsp_error)
  );

  morphcore_gemm_scheduler u_scheduler (
    .clk(clk), .rst_n(rst_n), .job_valid(job_valid), .job_ready(job_ready),
    .job_busy(job_busy), .job_m(job_m), .job_n(job_n), .job_k(job_k),
    .job_a_base(job_a_base), .job_b_base(job_b_base), .job_done(job_done), .job_error(job_error),
    .dma_start(dma_start), .dma_ready(dma_ready), .dma_done(dma_done), .dma_error(dma_error),
    .load_a0(load_a0), .load_a1(load_a1), .load_b0(load_b0), .load_b1(load_b1),
    .load_bank(load_bank), .load_tail(load_tail), .row_mask(row_mask), .col_mask(col_mask),
    .ctrl_req_valid(ctrl_req_valid), .ctrl_req_ready(ctrl_req_ready), .ctrl_req_write(ctrl_req_write),
    .ctrl_req_addr(ctrl_req_addr), .ctrl_req_data(ctrl_req_data), .ctrl_rsp_valid(ctrl_rsp_valid),
    .ctrl_rsp_error(npu_rsp_error), .ctrl_rsp_data(npu_rsp_data), .ctrl_rsp_ready(ctrl_rsp_ready),
    .result_valid(result_valid), .result_ready(result_ready), .result_row(result_row),
    .result_col(result_col), .result_data(result_data)
  );
endmodule

module morphcore_npu_gemm (
  input  wire        clk, rst_n,
  input  wire        job_valid,
  output wire        job_ready, job_busy,
  input  wire [10:0] job_m, job_n,
  input  wire [9:0]  job_k,
  input  wire [31:0] job_a_base, job_b_base,
  output wire        job_done, job_error,

  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready,

  output wire        result_valid,
  input  wire        result_ready,
  output wire [10:0] result_row, result_col,
  output wire [47:0] result_data // Two's-complement bits from the signed accumulator.
);
  morphcore_npu_gemm_core u_core (
    .scratch_req_valid(1'b0), .scratch_req_write(1'b0), .scratch_req_word(8'b0),
    .scratch_req_data(32'b0), .scratch_req_strb(4'b0), .scratch_req_ready(),
    .scratch_rsp_valid(), .scratch_rsp_data(), .scratch_rsp_ready(1'b0),
    .scratch_rsp_error(), .*
  );
endmodule
