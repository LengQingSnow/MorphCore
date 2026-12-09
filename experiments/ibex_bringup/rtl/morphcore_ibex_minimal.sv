// 3.8.1 simulation subsystem. Observability ports are sampled at the request handshake.
module morphcore_ibex_minimal (
  input logic clk_i, rst_ni,
  output logic fetch_o, output logic [31:0] pc_o,
  output logic data_req_o, data_we_o,
  output logic [3:0] data_be_o,
  output logic [31:0] data_addr_o, data_wdata_o,
  output logic data_valid_o, data_err_o, output logic [31:0] data_rdata_o
);
  localparam logic [31:0] RamBase = 32'h1000_0000,
                          Console = 32'h2000_0000, SimExit = 32'h2000_0004;
  logic [31:0] rom [0:1023], ram [0:1023];
  logic instr_valid, instr_err;
  logic [31:0] instr_rdata;
  string rom_path;
  initial begin
    if (!$value$plusargs("rom=%s", rom_path)) $fatal(1, "missing +rom=<file>");
    $readmemh(rom_path, rom);
  end

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      instr_valid <= 0;
      instr_err <= 0;
      instr_rdata <= '0;
      data_valid_o <= 0;
      data_err_o <= 0;
      data_rdata_o <= '0;
    end else begin
      instr_valid <= fetch_o;
      instr_err <= fetch_o && pc_o[31:12] != 0;
      if (fetch_o) instr_rdata <= rom[pc_o[11:2]];

      data_valid_o <= data_req_o;
      data_rdata_o <= '0;
      data_err_o <= 0;
      if (data_req_o) begin
        if (data_addr_o[31:12] == 0 && !data_we_o) begin
          data_rdata_o <= rom[data_addr_o[11:2]];
        end else if (data_addr_o[31:12] == RamBase[31:12]) begin
          if (data_we_o) begin
            for (int lane = 0; lane < 4; lane++)
              if (data_be_o[lane])
                ram[data_addr_o[11:2]][8*lane+:8] <= data_wdata_o[8*lane+:8];
          end else data_rdata_o <= ram[data_addr_o[11:2]];
        end else if (!(data_we_o &&
                      ((data_addr_o == Console && data_be_o[0]) ||
                       (data_addr_o == SimExit && data_be_o == 4'b1111)))) begin
          data_err_o <= 1;
        end
      end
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
    .instr_req_o(fetch_o), .instr_gnt_i(fetch_o), .instr_rvalid_i(instr_valid),
    .instr_addr_o(pc_o), .instr_rdata_i(instr_rdata), .instr_rdata_intg_i('0), .instr_err_i(instr_err),
    .data_req_o, .data_gnt_i(data_req_o), .data_rvalid_i(data_valid_o), .data_we_o,
    .data_be_o, .data_addr_o, .data_wdata_o, .data_wdata_intg_o(), .data_tag_o(),
    .data_rdata_i(data_rdata_o), .data_rdata_intg_i('0),
    .data_tag_i(ibex_pkg::IbexMuBiOff), .data_err_i(data_err_o),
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
