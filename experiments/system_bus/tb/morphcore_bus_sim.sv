// Integration test top: the bus and both masters are RTL. Memory and console are test devices.
module morphcore_bus_sim (
  input logic clk_i, rst_ni,
  input logic [3:0] grant_delay_i, rsp_delay_i,
  input logic dma_start_i, input logic [31:0] src_i, dst_i, words_i,
  output logic dma_ready_o, dma_done_o, dma_error_o,
  output logic [2:0] hreq, hgnt, hvalid, herr,
  output logic [2:0][31:0] haddr, hwdata, hrdata,
  output logic [2:0][3:0] hbe, output logic [2:0] hwe,
  output logic [2:0] dreq, dgnt, output logic [31:0] daddr, dwdata,
  output logic [3:0] dbe, output logic dwe,
  output logic tx_o, exit_o,
  input logic [9:0] inspect_i, output logic [31:0] ram_word_o
);
  logic [2:0] dvalid, derr;
  logic [2:0][31:0] drdata;
  assign hwe[0] = 0;
  assign hbe[0] = 4'hf;
  assign hwdata[0] = 0;
  morphcore_system_bus fabric (
    .clk_i, .rst_ni, .h_req_i(hreq), .h_we_i(hwe), .h_addr_i(haddr),
    .h_wdata_i(hwdata), .h_be_i(hbe), .h_gnt_o(hgnt), .h_valid_o(hvalid),
    .h_err_o(herr), .h_rdata_o(hrdata), .d_req_o(dreq), .d_we_o(dwe),
    .d_addr_o(daddr), .d_wdata_o(dwdata), .d_be_o(dbe), .d_gnt_i(dgnt),
    .d_valid_i(dvalid), .d_err_i(derr), .d_rdata_i(drdata)
  );
  morphcore_dma_bus_host dma_port (
    .clk_i, .rst_ni, .start_i(dma_start_i), .ready_o(dma_ready_o),
    .src_i, .dst_i, .words_i, .busy_o(), .done_o(dma_done_o), .error_o(dma_error_o),
    .req_o(hreq[2]), .we_o(hwe[2]), .addr_o(haddr[2]), .wdata_o(hwdata[2]), .be_o(hbe[2]),
    .gnt_i(hgnt[2]), .valid_i(hvalid[2]), .err_i(herr[2]), .rdata_i(hrdata[2])
  );
  logic [31:0] rom [0:1023], ram [0:1023];
  assign ram_word_o = ram[inspect_i];
  string romfile;
  initial begin
    if (!$value$plusargs("rom=%s", romfile)) $fatal(1,"missing +rom");
    $readmemh(romfile,rom);
  end

  logic [3:0] elapsed_q, remaining_q;
  logic [2:0] pending_q;
  logic [31:0] read_q;
  logic error_q;
  assign dgnt = (elapsed_q == grant_delay_i) ? dreq : 0;
  assign dvalid = (remaining_q == 0) ? pending_q : 0;
  assign derr = error_q ? dvalid : 0;
  assign drdata = {3{read_q}};
  assign tx_o = dgnt[2] && dwe && daddr == 32'h20000000 && dbe[0];
  assign exit_o = dgnt[2] && dwe && daddr == 32'h20000004 && dbe == 4'hf;
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      elapsed_q <= 0;
      remaining_q <= 0;
      pending_q <= 0;
      error_q <= 0;
      read_q <= 0;
    end else begin
      if (|dreq && !(|dgnt)) elapsed_q <= elapsed_q + 1'b1;
      else elapsed_q <= 0;
      if (|dgnt) begin
        pending_q <= dgnt;
        remaining_q <= rsp_delay_i;
        error_q <= dgnt[2] && !(tx_o || exit_o);
        read_q <= '0;
        if (dgnt[0]) read_q <= rom[daddr[11:2]];
        if (dgnt[1]) begin
          if (!dwe) read_q <= ram[daddr[11:2]];
          else for (int i=0; i<4; i++)
            if (dbe[i]) ram[daddr[11:2]][8*i+:8] <= dwdata[8*i+:8];
        end
      end else if (remaining_q != 0) remaining_q <= remaining_q - 1'b1;
      else pending_q <= 0;
    end
  end

  ibex_top_tracing #(
    .BaseIsa(ibex_pkg::BaseIsaRV32I), .RV32ZC(ibex_pkg::RV32Zca)
  ) cpu (
    .clk_i, .rst_ni, .test_en_i(1'b0), .scan_rst_ni(1'b1),
    .ram_cfg_icache_tag_i('{default: prim_ram_1p_pkg::RAM_1P_CFG_REQ_DEFAULT}),
    .ram_cfg_icache_data_i('{default: prim_ram_1p_pkg::RAM_1P_CFG_REQ_DEFAULT}),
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
    .irq_software_i(1'b0), .irq_timer_i(1'b0), .irq_external_i(1'b0), .irq_fast_i('0), .irq_nm_i(1'b0),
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
