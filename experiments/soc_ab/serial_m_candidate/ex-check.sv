module ex_check #(parameter integer Selection=2);
  logic clk=0, rst_n=1, issue=0, ready=0;
  logic [2:0] funct3=0;
  wire [31:0] instruction = {7'b0000001,5'd8,5'd5,funct3,5'd10,7'b0110011};
  logic [1:0] md_op, sign_mode, we;
  logic mult, div, select_mult, select_div, illegal;
  logic [6:0] alu_op;
  logic [4:0] ra, rb, rd;
  ibex_decoder #(.RV32M(Selection),.BaseIsa(0),.BranchTargetALU(1'b1)) decode (
    .cheriot_enable_i(4'b0), .branch_taken_i(1'b0), .instr_first_cycle_i(1'b1),
    .instr_rdata_i(instruction), .instr_rdata_alu_i(instruction), .illegal_c_insn_i(1'b0),
    .illegal_insn_o(illegal), .rf_raddr_a_o(ra), .rf_raddr_b_o(rb), .rf_waddr_o(rd),
    .alu_operator_o(alu_op), .mult_en_o(mult), .div_en_o(div), .mult_sel_o(select_mult),
    .div_sel_o(select_div), .multdiv_operator_o(md_op), .multdiv_signed_mode_o(sign_mode)
  );
  logic [31:0] a=0, b=0, result;
  logic valid;
  logic [67:0] intermediate=0, next_intermediate;
  always #5 clk=~clk;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) intermediate <= 0;
    else begin
      if (we[0]) intermediate[67:34] <= next_intermediate[67:34];
      if (we[1]) intermediate[33:0] <= next_intermediate[33:0];
    end
  end
  ibex_ex_block #(.RV32M(Selection), .BranchTargetALU(1'b1)) ex (
    .clk_i(clk), .rst_ni(rst_n), .alu_operator_i(alu_op), .alu_operand_a_i(a), .alu_operand_b_i(b),
    .bt_a_operand_i(32'b0), .bt_b_operand_i(32'b0), .multdiv_operator_i(md_op),
    .mult_en_i(issue & mult), .div_en_i(issue & div), .mult_sel_i(issue & select_mult), .div_sel_i(issue & select_div),
    .multdiv_signed_mode_i(sign_mode), .multdiv_operand_a_i(a), .multdiv_operand_b_i(b),
    .multdiv_ready_id_i(ready), .data_ind_timing_i(1'b0),
    .imd_val_we_o(we), .imd_val_d_o(next_intermediate), .imd_val_q_i(intermediate),
    .alu_adder_result_ex_o(), .result_ex_o(result), .branch_target_o(),
    .branch_decision_o(), .ex_valid_o(valid)
  );
  task automatic reset_mid_operation(input bit divide);
    @(negedge clk);
    a=32'hcafef00d; b=32'h0f9ac81b; funct3=divide ? 4 : 1;
    issue=1; ready=0;
    repeat(2) @(posedge clk);
    @(negedge clk); rst_n=0; issue=0;
    repeat(2) @(posedge clk);
    @(negedge clk); rst_n=1;
  endtask
  integer fd, count=0, scanned, fn, kind, signedness, elapsed;
  integer mins[8], maxs[8];
  logic [31:0] operand_a, operand_b, expected;
  initial begin
    for(int i=0;i<8;i++) begin mins[i]=999; maxs[i]=0; end
    #2; rst_n=0; repeat (2) @(negedge clk); rst_n=1;
    reset_mid_operation(0); reset_mid_operation(1);
    fd=$fopen("/build/vectors.txt","r");
    if (!fd) $fatal(1,"missing vectors.txt");
    while ((scanned=$fscanf(fd,"%d %d %d %h %h %h\n", fn,kind,signedness,operand_a,operand_b,expected))==6) begin
      @(negedge clk);
      a=operand_a; b=operand_b; funct3=fn[2:0];
      issue=1; ready=0; elapsed=1;
      #1;
      if (illegal || {ra,rb,rd} !== {5'd5,5'd8,5'd10} || md_op!==kind[1:0] || sign_mode!==signedness[1:0] || mult!==(fn<4) || div!==(fn>=4))
        $fatal(1,"bad instruction decode for %h",instruction);
      while (!valid && elapsed<=45) begin @(negedge clk); #1; elapsed++; end
      if (!valid || result !== expected)
        $fatal(1,"fn=%0d a=%h b=%h got=%h expected=%h latency=%0d",fn,a,b,result,expected,elapsed);
      if (elapsed<mins[fn]) mins[fn]=elapsed;
      if (elapsed>maxs[fn]) maxs[fn]=elapsed;
      repeat(2) begin
        @(negedge clk); #1;
        if (!valid || result !==expected) $fatal(1,"unstable result during writeback stall");
      end
      ready=1; @(posedge clk); #1; ready=0; issue=0;
      count++;
    end
    if (count!=1024) $fatal(1,"vector count %0d",count);
    for(int i=0;i<8;i++) $display("op=%0d minimum=%0d maximum=%0d",i,mins[i],maxs[i]);
    $display("PASS %0d vectors, each with two stalled result cycles, two mid-operation resets",count);
    $finish;
  end
endmodule
