// Bridge the existing DMA's separate read/write request and response ports.
module morphcore_dma_bus_host (
  input logic clk_i, rst_ni,
  input logic start_i, output logic ready_o,
  input logic [31:0] src_i, dst_i, words_i,
  output logic busy_o, done_o, error_o,
  output logic req_o, we_o, output logic [31:0] addr_o, wdata_o, output logic [3:0] be_o,
  input logic gnt_i, valid_i, err_i, input logic [31:0] rdata_i
);
  wire rd_req, wr_req, rd_ready, wr_ready;
  wire [31:0] rd_addr, wr_addr;
  wire [3:0] wr_be;
  assign req_o = rd_req || wr_req;
  assign we_o = wr_req;
  assign addr_o = wr_req ? wr_addr : rd_addr;
  assign be_o = wr_req ? wr_be : 4'hf;
  // The DMA holds exactly one transaction and enters the matching response state after grant.
  morphcore_dma dma (
    .clk(clk_i), .rst_n(rst_ni), .start_valid(start_i), .start_ready(ready_o),
    .cfg_src_addr(src_i), .cfg_dst_addr(dst_i), .cfg_word_count(words_i),
    .busy(busy_o), .done(done_o), .error(error_o),
    .rd_req_valid(rd_req), .rd_req_ready(gnt_i && !we_o), .rd_req_addr(rd_addr),
    .rd_rsp_valid(valid_i && rd_ready), .rd_rsp_ready(rd_ready), .rd_rsp_data(rdata_i), .rd_rsp_error(err_i),
    .wr_req_valid(wr_req), .wr_req_ready(gnt_i && we_o), .wr_req_addr(wr_addr),
    .wr_req_data(wdata_o), .wr_req_strb(wr_be),
    .wr_rsp_valid(valid_i && wr_ready), .wr_rsp_ready(wr_ready), .wr_rsp_error(err_i)
  );
endmodule
