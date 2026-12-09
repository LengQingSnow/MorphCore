// Assert reset between the falling-edge macro reset capture and the active write edge.
module tb_reset_at_write;
  logic clk=0, rst_n=0, request=0, write=0;
  logic [31:0] wdata=0;
  wire bank_grant,bank_valid,scratch_valid;
  wire [31:0] bank_data,scratch_data;
  always #5 clk=~clk;
  morphcore_soc_memory banks(.clk_i(clk),.rst_ni(rst_n),.sys_req_i(request),.sys_we_i(write),
    .sys_addr_i(32'h10000000),.sys_wdata_i(wdata),.sys_be_i(4'hf),.sys_gnt_o(bank_grant),
    .sys_valid_o(bank_valid),.sys_rdata_o(bank_data),.npu_req_i(1'b0),.npu_addr_i(32'd0),
    .npu_gnt_o(),.npu_valid_o(),.npu_rdata_o(),.npu_err_o());
  sram22_probe scratch(.clk,.rst_n,.req_valid(request),.req_write(write),.req_addr(8'd0),
    .req_wmask(4'hf),.req_data(wdata),.rsp_valid(scratch_valid),.rsp_data(scratch_data));
  task automatic accept(input bit we,input logic [31:0] data);
    @(negedge clk); #1; write=we; request=1; wdata=data;
    #1; if (!bank_grant) $fatal(1,"bank did not grant");
    @(posedge clk); #1; request=0;
  endtask
  task automatic read_both(input logic [31:0] expected);
    bit bank_ok, scratch_ok;
    bank_ok=0; scratch_ok=0;
    accept(0,0);
    repeat(6) begin
      @(posedge clk); #1;
      if(bank_valid) begin if(bank_data!==expected) $fatal(1,"bank %h != %h",bank_data,expected); bank_ok=1; end
      if(scratch_valid) begin if(scratch_data!==expected) $fatal(1,"scratch %h != %h",scratch_data,expected); scratch_ok=1; end
    end
    if (!(bank_ok && scratch_ok)) $fatal(1,"missing response");
  endtask
  initial begin
    repeat (3) @(posedge clk);
    @(negedge clk); #1; rst_n=1;
    accept(1,32'h12345678);
    repeat(6) @(posedge clk);
    read_both(32'h12345678);
    accept(1,32'hbaadf00d);
    @(negedge clk); #2; rst_n=0;
    repeat(2) @(posedge clk);
    @(negedge clk); #1; rst_n=1;
    read_both(32'h12345678);
    accept(1,32'h89abcdef);
    repeat(6) @(posedge clk);
    read_both(32'h89abcdef);
    $display("PASS_RESET_WRITE"); $finish;
  end
endmodule
