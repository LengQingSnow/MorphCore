module tb_fetch #(parameter ResetAll=0);
  reg clk_i=0,rst_ni=1,req_i=0,branch_i=0,ready_i=0,cheriot_force_uc_i=0;
  reg instr_gnt_i=0,instr_err_i=0,instr_rvalid_i=0;
  reg [31:0] addr_i=0,instr_rdata_i=0;
  wire [100:0] gold_o,candidate_o,negative_o;
  // Compare every declared output, even while the request/response valid bit is low.
`define OUTPUTS(vec) .valid_o(vec[100]),.rdata_o(vec[99:68]),.addr_o(vec[67:36]),.err_o(vec[35]),.err_plus2_o(vec[34]),.instr_req_o(vec[33]),.instr_addr_o(vec[32:1]),.busy_o(vec[0])
  pf_orig #(.ResetAll(ResetAll)) a(`OUTPUTS(gold_o),.*);
  pf_good #(.ResetAll(ResetAll)) b(`OUTPUTS(candidate_o),.*);
  pf_bad #(.ResetAll(ResetAll)) d(`OUTPUTS(negative_o),.*);
  integer samples=0;
  function automatic [31:0] random_next(input [31:0] value);
    reg [31:0] x;
    begin x=value^(value<<13); x=x^(x>>17); random_next=x^(x<<5); end
  endfunction
  task compare_at_settle;
    #1;
    if(gold_o!==candidate_o) $fatal(1,"output mismatch at %0t",$time);
    samples=samples+1;
  endtask
  task tick;
    compare_at_settle(); clk_i=1;compare_at_settle();clk_i=0;#1;
  endtask
  reg [31:0] random_state=32'hc01dcafe;
  initial begin
    #1;rst_ni=0;tick();rst_ni=1;
    // At E0: issue a branch to a halfword address at the end of the address space.
    addr_i=32'hffff_fffe;branch_i=1;req_i=1;instr_gnt_i=1;tick();
    branch_i=0;req_i=1;instr_gnt_i=0;compare_at_settle();
    if(gold_o[32:1]!==0 || !gold_o[33] || negative_o[32:1]!==32'hffff_fffc) $fatal(1,"negative control");
    $display("COUNTEREXAMPLE reset_all=%0d req=%b expected=%h candidate=%h broken=%h",ResetAll,
             gold_o[33],gold_o[32:1],candidate_o[32:1],negative_o[32:1]);
    // Positive check: ungranted requests remain stable while input branch/addresses change.
    tick();branch_i=1;addr_i=32'h80; tick();
    if(gold_o[32:1]!==0 || !gold_o[33]) $fatal(1,"held request changed");
    instr_gnt_i=1;branch_i=0;instr_rvalid_i=1;tick();
    repeat(8192) begin
      random_state=random_next(random_state);
      {instr_gnt_i,instr_err_i,instr_rvalid_i,req_i,branch_i,ready_i,cheriot_force_uc_i}=random_state[6:0];
      rst_ni=(random_state[21:16]!=0);
      addr_i=random_state;
      random_state=random_next(random_state); instr_rdata_i=random_state;
      tick();
    end
    $display("PREFETCH_AB_PASS reset_all=%0d samples=%0d",ResetAll,samples);
    $finish;
  end
endmodule
