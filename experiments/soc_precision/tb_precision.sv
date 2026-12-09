`timescale 1ns/1ps
module tb_precision;
  logic clk=0, rst_n=0, req=0, we=0;
  logic [31:0] addr=0, wd=0;
  logic [3:0] be=0;
  wire grant, valid, err;
  wire [31:0] rd;
  precision_dot_mmio dut(.clk_i(clk),.rst_ni(rst_n),.req_i(req),.we_i(we),
    .addr_i(addr),.wdata_i(wd),.be_i(be),.gnt_o(grant),.valid_o(valid),.err_o(err),.rdata_o(rd));
  integer cycles=0, n=0, reads=0, negative_checks=0, start_cycle;
  always #5 clk=~clk;
  initial if ($test$plusargs("dump")) begin
    $dumpfile("workload.vcd"); $dumpvars(0,dut);
  end
  task tick;
    @(posedge clk); @(negedge clk); cycles=cycles+1;
  endtask
  task bus(input bit wr,input [31:0] a,d,input [3:0] mask,input bit bad,output [31:0] val);
    req=1; we=wr; addr=a; wd=d; be=mask; #1;
    if (!grant) $fatal(1,"missing grant addr=%h",a);
    tick();
    if ({valid,err} !== {1'b1,bad}) $fatal(1,"bus addr=%h wr=%d err=%d wanted=%d",a,wr,err,bad);
    if (bad) negative_checks=negative_checks+1;
    val=rd; req=0;
  endtask
  logic [31:0] v;
  task configure(input [1:0] mode);
    bus(1,0,{30'd0,mode},15,0,v);
    bus(0,0,0,15,0,v); if (v!==mode) $fatal(1,"mode");
    n=0; start_cycle=cycles;
  endtask
  task send_term(input [31:0] ab,input [63:0] golden,input bit abusive);
    integer poll;
    logic [31:0] hi,lo;
    logic done;
    bus(1,4,ab,15,0,v);
    if (abusive) begin
      bus(1,4,32'h76543210,15,1,v);
      bus(1,0,1,1,1,v);
      bus(0,12,0,15,1,v);
    end
    done=0;
    for(poll=0;poll<30 && !done;poll=poll+1) begin
      bus(0,8,0,15,0,v); done=(v===0);
    end
    if (!done) $fatal(1,"no completion");
    bus(0,12,0,15,0,lo); bus(0,16,0,15,0,hi);
    if ({hi,lo} !== golden) $fatal(1,"vector %d expected %h got %h%h",n,golden,hi,lo);
    bus(0,20,0,15,0,v); n=n+1;
    if (v!==n) $fatal(1,"bad terms");
    reads=reads+1;
  endtask
  initial begin
    tick(); rst_n=1;
    bus(1,0,3,15,1,v); bus(1,0,2,14,1,v); bus(1,0,16,1,1,v);
    bus(1,4,0,7,1,v); bus(0,4,0,15,1,v); bus(1,8,0,15,1,v);
    bus(1,2,0,15,1,v); bus(0,24,0,15,1,v);
    bus(1,0,32'hffffffff & ~32'hff,1,0,v);
    configure(2); bus(1,4,32'h80008000,15,0,v);
    rst_n=0; tick(); rst_n=1;
    bus(0,8,0,15,0,v); if(v!==0) $fatal(1,"busy after reset");
    bus(0,20,0,15,0,v); if(v!==0) $fatal(1,"term after reset");
    // GENERATED_VECTORS
    $display("PRECISION_PYTHON_MATCH terms=%0d rejected=%0d",reads,negative_checks);
    $display("PRECISION_TB_PASS");
    $finish;
  end
endmodule
