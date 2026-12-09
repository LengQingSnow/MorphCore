module morphcore_soc (
  input logic clk_i, rst_ni, uart_rx_i,
  output logic uart_tx_o, input logic [7:0] gpio_i, output logic [7:0] gpio_o
);
  import morphcore_map_pkg::*;
  logic [2:0] hreq,hgnt,hvalid,herr,hwe,dreq,dgnt,dvalid,derr;
  logic [2:0][31:0] haddr,hwdata,hrdata,drdata;
  logic [2:0][3:0] hbe;
  logic [31:0] addr,wdata;
  logic [3:0] be;
  logic we;
  assign hwe[0]=0;
  assign hbe[0]=4'hf;
  assign hwdata[0]=0;
  morphcore_system_bus #(.ROM_BASE(ROM_BASE),.RAM_BASE(RAM_BASE),.ROM_BYTES(ROM_SIZE),
    .RAM_BYTES(RAM_SIZE),.IO_COUNT(IO_COUNT),.IO_BASES(IO_BASES),.IO_SIZES(IO_SIZES)) fabric(
    .clk_i,.rst_ni,.h_req_i(hreq),.h_we_i(hwe),.h_addr_i(haddr),.h_wdata_i(hwdata),
    .h_be_i(hbe),.h_gnt_o(hgnt),.h_valid_o(hvalid),.h_err_o(herr),.h_rdata_o(hrdata),
    .d_req_o(dreq),.d_addr_o(addr),.d_wdata_o(wdata),.d_be_o(be),.d_we_o(we),
    .d_gnt_i(dgnt),.d_valid_i(dvalid),.d_err_i(derr),.d_rdata_i(drdata));
  // ROM contents come from the exact linked firmware; surpluses in this window read as zero.
  assign dgnt[0]=dreq[0];
  assign derr[0]=0;
  always_ff @(posedge clk_i) dvalid[0]<=rst_ni && dreq[0];
  morphcore_boot_rom boot(.clk_i,.en_i(dreq[0]),.word_i(addr[13:2]),.data_o(drdata[0]));

  logic sys_gnt,sys_valid,nmem_req,nmem_gnt,nmem_valid,nmem_err;
  logic [31:0] sys_rdata,nmem_addr,nmem_rdata;
  wire bank_window=addr[31:12]==ACT_BASE[31:12] || addr[31:12]==WEIGHT_BASE[31:12];
  logic io_bank_q;
  always_ff @(posedge clk_i) if(sys_gnt) io_bank_q<=dreq[2];
  morphcore_soc_memory memory(.clk_i,.rst_ni,.sys_req_i(dreq[1] || (dreq[2] && bank_window)),.sys_we_i(we),
    .sys_addr_i(addr),.sys_wdata_i(wdata),.sys_be_i(be),.sys_gnt_o(sys_gnt),.sys_valid_o(sys_valid),
    .sys_rdata_o(sys_rdata),.npu_req_i(nmem_req),.npu_addr_i(nmem_addr),.npu_gnt_o(nmem_gnt),
    .npu_valid_o(nmem_valid),.npu_err_o(nmem_err),.npu_rdata_o(nmem_rdata));
  assign dgnt[1]=sys_gnt && dreq[1];
  assign dvalid[1]=sys_valid && !io_bank_q;
  assign drdata[1]=sys_rdata;
  assign derr[1]=0;

  logic dready,dbusy,ddone,derror,dstart;
  logic [31:0] dsrc,ddst,dwords;
  morphcore_dma_bus_host dma_host(.clk_i,.rst_ni,.start_i(dstart),.ready_o(dready),.src_i(dsrc),
    .dst_i(ddst),.words_i(dwords),.busy_o(dbusy),.done_o(ddone),.error_o(derror),
    .req_o(hreq[2]),.we_o(hwe[2]),.addr_o(haddr[2]),.wdata_o(hwdata[2]),.be_o(hbe[2]),
    .gnt_i(hgnt[2]),.valid_i(hvalid[2]),.err_i(herr[2]),.rdata_i(hrdata[2]));
  logic [31:0] cycles_q,dma_bytes_q,wait_q;
  logic dma_write_q;
  always_ff @(posedge clk_i) begin
    if(!rst_ni) begin cycles_q<=0; dma_bytes_q<=0; wait_q<=0; dma_write_q<=0; end
    else begin
      cycles_q<=cycles_q+1;
      if (|(hreq & ~hgnt)) wait_q<=wait_q+1;
      if(hgnt[2]) dma_write_q<=hwe[2];
      if(hvalid[2] && !herr[2] && dma_write_q) dma_bytes_q<=dma_bytes_q+4;
    end
  end

  logic pgnt,pvalid,perr,ngnt,nvalid,nerr,ndone,timer_irq,external_irq;
  logic [31:0] pdata,ndata;
  wire n_window=addr[31:12]==NPU_BASE[31:12] || addr[31:12]==OUTPUT_BASE[31:12];
  morphcore_peripherals io(.clk_i,.rst_ni,.req_i(dreq[2] && !bank_window && !n_window),
    .we_i(we),.addr_i(addr),.wdata_i(wdata),.be_i(be),.gnt_o(pgnt),.valid_o(pvalid),
    .err_o(perr),.rdata_o(pdata),.uart_rx_i,.uart_tx_o,.gpio_i,.gpio_o,.timer_irq_o(timer_irq),
    .external_irq_o(external_irq),.npu_done_i(ndone),.dma_ready_i(dready),.dma_busy_i(dbusy),
    .dma_done_i(ddone),.dma_error_i(derror),.dma_start_o(dstart),.dma_src_o(dsrc),
    .dma_dst_o(ddst),.dma_words_o(dwords));
  morphcore_npu_device npu(.clk_i,.rst_ni,.req_i(dreq[2] && n_window),.we_i(we),
    .addr_i(addr),.wdata_i(wdata),.be_i(be),.gnt_o(ngnt),.valid_o(nvalid),.err_o(nerr),
    .rdata_o(ndata),.total_cycles_i(cycles_q),.dma_bytes_i(dma_bytes_q),.bus_wait_i(wait_q),
    .npu_done_o(ndone),.mem_req_o(nmem_req),.mem_addr_o(nmem_addr),.mem_gnt_i(nmem_gnt),
    .mem_valid_i(nmem_valid),.mem_err_i(nmem_err),.mem_rdata_i(nmem_rdata));
  // All device grants are qualified by the decoded request; only the selected device can acknowledge.
  assign dgnt[2]=dreq[2] && (bank_window ? sys_gnt : n_window ? ngnt : pgnt);
  assign dvalid[2]=(sys_valid && io_bank_q) || pvalid || nvalid;
  assign derr[2]=(pvalid && perr) || (nvalid && nerr);
  assign drdata[2]=nvalid ? ndata : pvalid ? pdata : sys_rdata;
  ibex_top #(
    .WritebackStage(1'b1), .BranchTargetALU(1'b1),
    .RV32M(ibex_pkg::RV32MSlow),
    .BaseIsa(ibex_pkg::BaseIsaRV32I), .RV32ZC(ibex_pkg::RV32Zca)
  ) cpu (
    .clk_i, .rst_ni, .test_en_i(1'b0), .scan_rst_ni(1'b1),
    .ram_cfg_icache_tag_i({ibex_pkg::IC_NUM_WAYS{prim_ram_1p_pkg::RAM_1P_CFG_REQ_DEFAULT}}),
    .ram_cfg_icache_data_i({ibex_pkg::IC_NUM_WAYS{prim_ram_1p_pkg::RAM_1P_CFG_REQ_DEFAULT}}),
    .ram_cfg_icache_tag_o(), .ram_cfg_icache_data_o(),
    .hart_id_i('0), .boot_addr_i('0), .trvk_heap_base_addr_i('0),
    .instr_req_o(hreq[0]), .instr_gnt_i(hgnt[0]), .instr_rvalid_i(hvalid[0]),
    .instr_addr_o(haddr[0]), .instr_rdata_i(hrdata[0]), .instr_rdata_intg_i('0), .instr_err_i(herr[0]),
    .data_req_o(hreq[1]), .data_gnt_i(hgnt[1]), .data_rvalid_i(hvalid[1]), .data_we_o(hwe[1]),
    .data_be_o(hbe[1]), .data_addr_o(haddr[1]), .data_wdata_o(hwdata[1]), .data_wdata_intg_o(), .data_tag_o(),
    .data_rdata_i(hrdata[1]), .data_rdata_intg_i('0),
    .data_tag_i(ibex_pkg::IbexMuBiOff), .data_err_i(herr[1]),
    .trvk_revbm_req_o(), .trvk_revbm_gnt_i(1'b0), .trvk_revbm_rvalid_i(1'b0),
    .trvk_revbm_addr_o(), .trvk_revbm_rdata_i('0), .trvk_revbm_rdata_intg_i('0), .trvk_revbm_err_i(1'b0),
    .irq_software_i(1'b0), .irq_timer_i(timer_irq), .irq_external_i(external_irq), .irq_fast_i('0), .irq_nm_i(1'b0),
    .scramble_key_valid_i(1'b0), .scramble_key_i('0), .scramble_nonce_i('0), .scramble_req_o(),
    .debug_req_i(1'b0), .crash_dump_o(), .double_fault_seen_o(),
    .fetch_enable_i(ibex_pkg::IbexMuBiOn), .mcounteren_writable_i(ibex_pkg::IbexMuBiOn),
    .alert_minor_o(), .alert_major_internal_o(), .alert_major_bus_o(), .core_sleep_o(),
    .lockstep_cmp_en_o(), .data_req_shadow_o(), .data_we_shadow_o(), .data_be_shadow_o(),
    .data_addr_shadow_o(), .data_wdata_shadow_o(), .data_wdata_intg_shadow_o(),
    .instr_req_shadow_o(), .instr_addr_shadow_o(), .trvk_revbm_req_shadow_o(), .trvk_revbm_addr_shadow_o(),
    .cheriot_enable_i(ibex_pkg::IbexMuBiOff), .cheriot_enable_shadow_i(ibex_pkg::IbexMuBiOff),
    .cheriot_enable_cmp_i(ibex_pkg::IbexMuBiOff)
  );
endmodule
