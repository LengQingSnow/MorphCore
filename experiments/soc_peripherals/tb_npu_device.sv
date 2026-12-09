module tb_npu_device;
  localparam [31:0] NPU=32'h40000000, OUT=32'h52000000, A=32'h50000000, B=32'h51000000;
  logic clk=0,rst_n=0,req=0,we=0;
  logic [31:0] addr=0,wd=0;
  logic [3:0] be=0;
  wire gnt,valid,err,irq,mreq;
  wire [31:0] rd,ma;
  logic mv=0,me=0;
  logic [31:0] mr=0,saved_addr;
  integer cycle=0,delay=-1,waits=0,irqs=0;
  bit release_mem=0, inject=0, mem_pending=0;
  wire mgnt = release_mem && mreq && delay<0 && !mv && cycle%3 != 0;
  always #5 clk=~clk;
  morphcore_npu_device dut(.clk_i(clk),.rst_ni(rst_n),.req_i(req),.we_i(we),
    .addr_i(addr),.wdata_i(wd),.be_i(be),.gnt_o(gnt),.valid_o(valid),.err_o(err),
    .rdata_o(rd),.total_cycles_i(32'h1357),.dma_bytes_i(32'h2468),.bus_wait_i(32'h3456),
    .npu_done_o(irq),.mem_req_o(mreq),.mem_addr_o(ma),.mem_gnt_i(mgnt),.mem_valid_i(mv),
    .mem_err_i(me),.mem_rdata_i(mr));
  function automatic [31:0] operand(input [31:0] p);
    int k;
    logic [31:0] word;
    if (p>=B) begin
      k=(p-B)/4;
      word={8'h55,8'(2*k-3),8'(-k-1),8'(k+1)};
    end else begin
      k=(p-A)/4;
      word={16'h6666,8'(3-k),8'(k-2)};
    end
    return word;
  endfunction
  always @(posedge clk) if (rst_n) begin
    cycle<=cycle+1;
    if (irq) irqs<=irqs+1;
    if ((mreq && !mgnt) || (mem_pending && !mv)) waits<=waits+1;
    mv<=0;
    if (mgnt) begin
      if (mem_pending) $fatal(1,"second outstanding read");
      if (ma[1:0]!=0 || !((ma>=A && ma<A+20)||(ma>=B && ma<B+20)))
        $fatal(1,"unexpected read address %h",ma);
      saved_addr<=ma;
      delay<=2+cycle%4;
      mem_pending<=1;
    end else if (delay==0) begin
      mv<=1; me<=inject; mr<=operand(saved_addr); delay<=-1;
    end else if (delay>0) delay<=delay-1;
    if (mv) mem_pending<=0;
  end
  logic [31:0] ans;
  task automatic bus(input bit w,input [31:0] a,d,input [3:0] lanes,input bit expected_err,
                     output logic [31:0] value);
    @(negedge clk); req=1; we=w; addr=a; wd=d; be=lanes;
    if ($test$plusargs("TRACE_BUS")) $display("TEST MMIO cycle=%0d write=%b addr=%h",cycle,w,a);
    @(posedge clk); while(gnt!==1) @(posedge clk);
    @(negedge clk); req=0;
    // The fabric can change address after a grant. Responses belong to the latched subtarget.
    addr=32'hdeadc0de; wd=~d; be=~lanes;
    while(valid!==1) @(negedge clk);
    if (err!==expected_err) $fatal(1,"MMIO %h expected error %b got %b",a,expected_err,err);
    value=rd;
    if (err && value!==0) $fatal(1,"error returned payload");
    @(posedge clk); #1;
    if (valid!==0) $fatal(1,"repeated response");
  endtask
  task automatic put(input [31:0] a,d);
    logic [31:0] dummy; bus(1,a,d,15,0,dummy);
  endtask
  task automatic geteq(input [31:0] a,v);
    logic [31:0] got; bus(0,a,0,15,0,got);
    if(got!==v) $fatal(1,"%h actual %h expected %h",a,got,v);
  endtask
  task automatic finish_job(input [31:0] status);
    logic [31:0] got;
    do bus(0,NPU+4,0,15,0,got); while(got==1);
    if (got!==status) $fatal(1,"final status %h expected %h",got,status);
  endtask
  initial begin
    repeat(4) @(negedge clk); rst_n=1;
    geteq(NPU+32'h200,32'h1357); geteq(NPU+32'h210,32'h2468); geteq(NPU+32'h214,32'h3456);
    bus(1,NPU+32'h200,0,15,1,ans); bus(0,NPU+32'h220,0,15,1,ans);
    bus(0,OUT+992,0,15,1,ans); bus(0,NPU+32'h800,0,15,1,ans);
    bus(0,NPU+32'h101,0,15,1,ans); bus(0,NPU+32'h120,0,15,1,ans);
    put(OUT,32'h12345678); geteq(NPU+'h420,32'h12345678);
    bus(1,NPU+'h7fc,32'habcd0123,15,0,ans); bus(1,OUT+988,32'h0000ef00,2,0,ans);
    geteq(NPU+'h7fc,32'habcdef23);
    put(NPU+'h100,2); put(NPU+'h104,32'h0005fed4);
    do bus(0,NPU+'h108,0,15,0,ans); while(ans==1);
    geteq(NPU+'h10c,32'hfffffa24); geteq(NPU+'h110,32'hffffffff); geteq(NPU+'h114,1);
    $display("PASS output alias bounds and byte masks; precision subtarget INT16 -300 * 5 = -1500");
    put(NPU+8,32'h14); put(NPU+12,A); put(NPU+16,B);
    put(NPU+'h14,32'h00030002); put(NPU+'h18,5); put(NPU+'h24,1);
    put(NPU,1); geteq(NPU+4,1);
    bus(1,NPU,1,15,1,ans); bus(0,OUT,0,15,1,ans); release_mem=1;
    finish_job(2);
    geteq(OUT,32'h0014f60a); geteq(OUT+4,32'h00f1fb05);
    geteq(NPU+'h20c,30); geteq(NPU+'h218,1); geteq(NPU+'h21c,0);
    geteq(NPU+'h208,waits);
    bus(0,NPU+'h204,0,15,0,ans); if (!ans || irqs!=1) $fatal(1,"missing busy count or IRQ");
    $display("NPU_DEVICE_RESULT 0014f60a 00f1fb05 macs=30 wait=%0d busy=%0d",waits,ans);
    inject=1; put(NPU,1); finish_job(4);
    geteq(NPU+'h20c,30); geteq(NPU+'h218,1); geteq(NPU+'h21c,1);
    if(irqs!=2) $fatal(1,"missing error IRQ");
    inject=0; put(NPU,1); finish_job(2);
    geteq(NPU+'h20c,60); geteq(NPU+'h218,2); geteq(NPU+'h21c,1); geteq(NPU+'h208,waits);
    if(irqs!=3) $fatal(1,"duplicate or missing retirement IRQ");
    $display("MORPHCORE_NPU_DEVICE_PASS correct writeback, 3 retire IRQs, 2 x 30 MAC, 1 error and recovery");
    $finish;
  end
  initial begin #1000000; $fatal(1,"watchdog addr=%h owner=%b req=%b gnt=%b valid=%b cmd_valid=%b dot_valid=%b",addr,dut.owner_q,req,gnt,valid,dut.cmd_valid,dut.dot_valid); end
endmodule
