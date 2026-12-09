// Shared single-port SRAM banks. Port 0 belongs to the system bus, port 1 to the NPU reader.
module morphcore_soc_memory(
  input logic clk_i,rst_ni,
  input logic sys_req_i,sys_we_i,input logic [31:0] sys_addr_i,sys_wdata_i,input logic [3:0] sys_be_i,
  output logic sys_gnt_o,sys_valid_o,output logic [31:0] sys_rdata_o,
  input logic npu_req_i,input logic [31:0] npu_addr_i,
  output logic npu_gnt_o,npu_valid_o,npu_err_o,output logic [31:0] npu_rdata_o
);
  import morphcore_map_pkg::*;
  logic prefer_npu_q, owner_q, failed_q, write_q;
  logic [1:0] age_q;
  logic [3:0] bank_q;
  logic [7:0] word_q;
  logic [31:0] wdata_q;
  logic [3:0] be_q;
  wire choose_npu = npu_req_i && (!sys_req_i || prefer_npu_q);
  wire free_port = rst_ni && age_q == 0;
  assign npu_gnt_o = free_port && choose_npu;
  assign sys_gnt_o = free_port && sys_req_i && !choose_npu;
  wire accepted = sys_gnt_o || npu_gnt_o;
  wire [31:0] a = choose_npu ? npu_addr_i : sys_addr_i;
  wire act = a[31:12] == ACT_BASE[31:12];
  wire weight = a[31:12] == WEIGHT_BASE[31:12];
  wire system = a[31:12] == RAM_BASE[31:12];
  wire legal = a[1:0]==0 && (act || weight || (!choose_npu && system));
  wire [31:0] outputs [0:11];
  // SRAM rstb is sampled by the macro. Launch it halfway between rising edges.
  logic macro_reset_n;
  always_ff @(negedge clk_i) macro_reset_n <= rst_ni;
  // Capture address and write data before the macro, then register its read data.
  for(genvar b=0;b<12;b++) begin: g_bank
    sram22_256x32m4w8 u_mem(.clk(clk_i),.rstb(macro_reset_n),.ce(rst_ni && age_q==1 && bank_q==4'(b) && !failed_q),
      .we(write_q),.wmask(be_q),.addr(word_q),.din(wdata_q),.dout(outputs[b]));
  end
  logic [31:0] payload_q;
  assign sys_valid_o = rst_ni && age_q==3 && !owner_q;
  assign npu_valid_o = rst_ni && age_q==3 && owner_q;
  assign npu_err_o = npu_valid_o && failed_q;
  assign sys_rdata_o = payload_q;
  assign npu_rdata_o = payload_q;
  always_ff @(posedge clk_i) begin
    if(!rst_ni) begin age_q<=0; prefer_npu_q<=0; end
    else if(accepted) begin
      owner_q<=choose_npu; prefer_npu_q<=!choose_npu; failed_q<=!legal;
      write_q<=!choose_npu && sys_we_i; be_q<=sys_be_i; wdata_q<=sys_wdata_i;
      bank_q<={weight ? 2'd2 : act ? 2'd1 : 2'd0,a[11:10]}; word_q<=a[9:2]; age_q<=1;
    end else if(age_q!=0) age_q<=age_q+1'b1;
    if(age_q==2) payload_q<=(!failed_q && !write_q) ? outputs[bank_q] : 32'd0;
  end
endmodule
