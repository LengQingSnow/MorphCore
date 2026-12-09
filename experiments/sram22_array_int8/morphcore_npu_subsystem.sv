module morphcore_npu_subsystem #(
  parameter bit DOUBLE_BUFFER = 1'b0
) (
  input  wire        clk,
  input  wire        rst_n,
  input  wire        req_valid,
  output wire        req_ready,
  input  wire        req_write,
  input  wire [31:0] req_addr,
  input  wire [31:0] req_wdata,
  input  wire [3:0]  req_wstrb,
  output wire        rsp_valid,
  input  wire        rsp_ready,
  output logic [31:0] rsp_rdata,
  output logic       rsp_error
);
  // Host byte addresses. The DMA stores absolute addresses in SRC and DST.
  localparam logic [31:0] RAM_BASE   = 32'h1000_0000; // 16 words
  localparam logic [31:0] DMA_SRC    = 32'h3000_0000;
  localparam logic [31:0] DMA_DST    = 32'h3000_0004;
  localparam logic [31:0] DMA_LEN    = 32'h3000_0008; // word count
  localparam logic [31:0] DMA_CTRL   = 32'h3000_000c; // START at bit 0
  localparam logic [31:0] DMA_STATUS = 32'h3000_0010; // BUSY, DONE, ERROR
  localparam logic [31:0] NPU_BASE   = 32'h4000_0000;

  typedef enum logic [1:0] {HOST_IDLE, HOST_LOCAL, HOST_RAM, HOST_NPU} host_state_t;
  host_state_t host_state_q;
  logic [31:0] local_data_q;
  logic local_error_q;

  logic [31:0] dma_src_q, dma_dst_q, dma_len_q;
  wire dma_start_ready, dma_busy, dma_done, dma_error;
  wire dma_rd_req_valid, dma_rd_req_ready, dma_rd_rsp_valid, dma_rd_rsp_ready;
  wire dma_wr_req_valid, dma_wr_req_ready, dma_wr_rsp_valid, dma_wr_rsp_ready;
  wire [31:0] dma_rd_addr, dma_wr_addr, dma_wr_data;
  wire [3:0] dma_wr_strb;

  logic [31:0] ram [0:15];
  logic ram_pending_q, ram_owner_dma_q, ram_error_q;
  logic [31:0] ram_data_q;

  logic npu_pending_q, npu_owner_dma_q;
  wire npu_req_ready, npu_rsp_valid, npu_rsp_error;
  wire [31:0] npu_rsp_data;

  wire host_idle = rst_n && host_state_q == HOST_IDLE;
  wire host_ram_sel = req_addr[31:6] == RAM_BASE[31:6];
  wire host_npu_sel = req_addr[31:7] == NPU_BASE[31:7];
  wire host_ram_req = host_idle && req_valid && host_ram_sel;
  wire host_npu_req = host_idle && req_valid && host_npu_sel;

  // One outstanding request per target. DMA has priority on a tie.
  wire ram_slot = rst_n && !ram_pending_q;
  wire npu_slot = rst_n && !npu_pending_q && npu_req_ready;
  assign req_ready = host_idle &&
                     (!host_ram_sel || (ram_slot && !dma_rd_req_valid)) &&
                     (!host_npu_sel || (npu_slot && !dma_wr_req_valid));
  wire host_fire = req_valid && req_ready;

  // RAM request selection, followed by registered data and response owner.
  wire [31:0] ram_addr = dma_rd_req_valid ? dma_rd_addr : req_addr;
  wire ram_addr_valid = ram_addr[31:6] == RAM_BASE[31:6] && ram_addr[1:0] == 2'b00;
  wire ram_fire = ram_slot && (dma_rd_req_valid || host_ram_req);
  wire ram_rsp_ready = ram_owner_dma_q ? dma_rd_rsp_ready :
                       (host_state_q == HOST_RAM && rsp_ready);
  assign dma_rd_req_ready = ram_slot;
  assign dma_rd_rsp_valid = ram_pending_q && ram_owner_dma_q;

  always_ff @(posedge clk) begin
    if (ram_fire && ram_addr_valid && !dma_rd_req_valid && req_write)
      for (int lane = 0; lane < 4; lane++)
        if (req_wstrb[lane])
          ram[ram_addr[5:2]][8*lane+:8] <= req_wdata[8*lane+:8];
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      ram_pending_q <= 1'b0;
      ram_owner_dma_q <= 1'b0;
      ram_error_q <= 1'b0;
      ram_data_q <= 32'b0;
    end else if (ram_fire) begin
      ram_pending_q <= 1'b1;
      ram_owner_dma_q <= dma_rd_req_valid;
      ram_error_q <= !ram_addr_valid;
      ram_data_q <= ram_addr_valid && (dma_rd_req_valid || !req_write) ?
                    ram[ram_addr[5:2]] : 32'b0;
    end else if (ram_pending_q && ram_rsp_ready)
      ram_pending_q <= 1'b0;
  end

  // DMA can write operand words of enabled banks. A control or unmapped
  // destination goes to the NPU's error response path.
  wire dma_bank0 = dma_wr_addr[31:4] == NPU_BASE[31:4];
  wire dma_bank1 = DOUBLE_BUFFER && dma_wr_addr[31:4] == NPU_BASE[31:4] + 28'd2;
  wire dma_operand_addr = (dma_bank0 || dma_bank1) && dma_wr_addr[1:0] == 2'b00;
  wire [31:0] dma_npu_offset = dma_operand_addr ? {25'b0, dma_wr_addr[6:0]} : 32'hffff_ffff;
  wire npu_req_valid = rst_n && !npu_pending_q && (dma_wr_req_valid || host_npu_req);
  wire npu_rsp_ready = npu_pending_q &&
                       (npu_owner_dma_q ? dma_wr_rsp_ready :
                        (host_state_q == HOST_NPU && rsp_ready));
  assign dma_wr_req_ready = npu_slot;
  assign dma_wr_rsp_valid = npu_pending_q && npu_owner_dma_q && npu_rsp_valid;

  morphcore_sram_mmio #(.DOUBLE_BUFFER(DOUBLE_BUFFER)) u_npu (
    .clk(clk), .rst_n(rst_n),
    .req_valid(npu_req_valid), .req_ready(npu_req_ready),
    .req_write(dma_wr_req_valid || req_write),
    .req_addr(dma_wr_req_valid ? dma_npu_offset : {25'b0, req_addr[6:0]}),
    .req_wdata(dma_wr_req_valid ? dma_wr_data : req_wdata),
    .req_wstrb(dma_wr_req_valid ? dma_wr_strb : req_wstrb),
    .rsp_valid(npu_rsp_valid), .rsp_ready(npu_rsp_ready),
    .rsp_rdata(npu_rsp_data), .rsp_error(npu_rsp_error)
  );

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      npu_pending_q <= 1'b0;
      npu_owner_dma_q <= 1'b0;
    end else if (npu_req_valid && npu_req_ready) begin
      npu_pending_q <= 1'b1;
      npu_owner_dma_q <= dma_wr_req_valid;
    end else if (npu_rsp_valid && npu_rsp_ready)
      npu_pending_q <= 1'b0;
  end

  wire dma_start_requested = req_wstrb[0] && req_wdata[0];
  wire dma_start = host_fire && req_write && req_addr == DMA_CTRL && dma_start_requested;
  morphcore_dma u_dma (
    .clk(clk), .rst_n(rst_n), .start_valid(dma_start), .start_ready(dma_start_ready),
    .cfg_src_addr(dma_src_q), .cfg_dst_addr(dma_dst_q), .cfg_word_count(dma_len_q),
    .busy(dma_busy), .done(dma_done), .error(dma_error),
    .rd_req_valid(dma_rd_req_valid), .rd_req_ready(dma_rd_req_ready), .rd_req_addr(dma_rd_addr),
    .rd_rsp_valid(dma_rd_rsp_valid), .rd_rsp_ready(dma_rd_rsp_ready),
    .rd_rsp_data(ram_data_q), .rd_rsp_error(ram_error_q),
    .wr_req_valid(dma_wr_req_valid), .wr_req_ready(dma_wr_req_ready),
    .wr_req_addr(dma_wr_addr), .wr_req_data(dma_wr_data), .wr_req_strb(dma_wr_strb),
    .wr_rsp_valid(dma_wr_rsp_valid), .wr_rsp_ready(dma_wr_rsp_ready), .wr_rsp_error(npu_rsp_error)
  );

  function automatic [31:0] update_bytes(
    input [31:0] old_word, new_word, input [3:0] strobe
  );
    for (int lane = 0; lane < 4; lane++)
      update_bytes[8*lane+:8] = strobe[lane] ? new_word[8*lane+:8] : old_word[8*lane+:8];
  endfunction

  // The host remembers which target owes its response until the host takes it.
  assign rsp_valid = rst_n &&
                     (host_state_q == HOST_LOCAL ||
                      (host_state_q == HOST_RAM && ram_pending_q && !ram_owner_dma_q) ||
                      (host_state_q == HOST_NPU && npu_pending_q && !npu_owner_dma_q && npu_rsp_valid));

  always_comb begin
    case (host_state_q)
      HOST_LOCAL: {rsp_error, rsp_rdata} = {local_error_q, local_data_q};
      HOST_RAM:   {rsp_error, rsp_rdata} = {ram_error_q, ram_data_q};
      HOST_NPU:   {rsp_error, rsp_rdata} = {npu_rsp_error, npu_rsp_data};
      default:    {rsp_error, rsp_rdata} = '0;
    endcase
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      host_state_q <= HOST_IDLE;
      local_data_q <= 32'b0;
      local_error_q <= 1'b0;
      dma_src_q <= 32'b0;
      dma_dst_q <= 32'b0;
      dma_len_q <= 32'b0;
    end else if (host_fire) begin
      if (host_ram_sel)
        host_state_q <= HOST_RAM;
      else if (host_npu_sel)
        host_state_q <= HOST_NPU;
      else begin
        host_state_q <= HOST_LOCAL;
        local_data_q <= 32'b0;
        local_error_q <= 1'b0;
        if (req_write) begin
          case (req_addr)
            DMA_SRC, DMA_DST, DMA_LEN: begin
              if (dma_busy)
                local_error_q <= 1'b1;
              else case (req_addr)
                DMA_SRC: dma_src_q <= update_bytes(dma_src_q, req_wdata, req_wstrb);
                DMA_DST: dma_dst_q <= update_bytes(dma_dst_q, req_wdata, req_wstrb);
                DMA_LEN: dma_len_q <= update_bytes(dma_len_q, req_wdata, req_wstrb);
                default: ;
              endcase
            end
            DMA_CTRL: local_error_q <= dma_start_requested && !dma_start_ready;
            default: local_error_q <= 1'b1;
          endcase
        end else begin
          case (req_addr)
            DMA_SRC:    local_data_q <= dma_src_q;
            DMA_DST:    local_data_q <= dma_dst_q;
            DMA_LEN:    local_data_q <= dma_len_q;
            DMA_STATUS: local_data_q <= {29'b0, dma_error, dma_done, dma_busy};
            default:    local_error_q <= 1'b1;
          endcase
        end
      end
    end else if (rsp_valid && rsp_ready)
      host_state_q <= HOST_IDLE;
  end
endmodule
