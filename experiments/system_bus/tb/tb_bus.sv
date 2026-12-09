module tb_bus;
  logic clk=0, rst_n=0;
  logic [2:0] req, we, gnt, valid, err, dreq, dgnt, dv, de;
  logic [2:0][31:0] addr, wd, rd, dr;
  logic [2:0][3:0] be;
  logic [31:0] da, dd;
  logic [3:0] db;
  logic dw;
  integer tests=0;
  morphcore_system_bus dut(.clk_i(clk),.rst_ni(rst_n),.h_req_i(req),.h_we_i(we),
    .h_addr_i(addr),.h_wdata_i(wd),.h_be_i(be),.h_gnt_o(gnt),.h_valid_o(valid),
    .h_err_o(err),.h_rdata_o(rd),.d_req_o(dreq),.d_we_o(dw),.d_addr_o(da),
    .d_wdata_o(dd),.d_be_o(db),.d_gnt_i(dgnt),.d_valid_i(dv),.d_err_i(de),.d_rdata_i(dr));

  task tick;
    #4; clk=1; #4; clk=0; #1;
  endtask
  task check(input logic ok, input string msg);
    if (ok !== 1'b1) $fatal(1,"%s at %0t",msg,$time);
  endtask
  task reset_bus;
    rst_n=0; #1; check({gnt,dreq,valid,err}===0,"outputs active at reset");
    tick(); req=0; dgnt=0; dv=0; de=0; rst_n=1; #1;
  endtask
  task take(input int host);
    #1; check(gnt === (3'b1<<host) && valid===0,"wrong arbiter grant");
    tick(); check(gnt===0,"accepted two owners");
  endtask
  task response(input int h, input bit error_flag, input logic [31:0] data);
    #1;
    check(valid === (3'b1<<h),"wrong response owner");
    check(err === (error_flag ? (3'b1<<h):3'b0),"wrong error owner");
    for (int i=0;i<3;i++) check(rd[i] === ((i==h && !error_flag) ? data:32'b0),"wrong data/leaked response");
  endtask
  // Slave can hold grant low, delay its reply or reply on the grant edge.
  task serve(input int h, input int dev, input int stalls, input int delay_cycles, input bit error_flag);
    logic [31:0] a,w,data;
    logic [3:0] lanes;
    logic wr;
    a=addr[h]; w=wd[h]; lanes=be[h]; wr=we[h]; data=32'h600d0000+tests;
    take(h);
    // The host may present a different payload as soon as the bus accepts the first one.
    addr[h]=~a; wd[h]=~w; be[h]=~lanes; we[h]=~wr;
    dv=(3'b001<<((dev+1)%3)); de=dv; #1;
    repeat (stalls) begin
      check(dreq===(3'b1<<dev) && da===a && dd===w && db===lanes && dw===wr,"slave stall changed payload");
      check(valid===0,"wrong target responded during stall"); tick();
    end
    dgnt=(3'b001<<dev); dr[dev]=data;
    if (delay_cycles==0) begin
      dv=dgnt; de=error_flag ? dgnt:0;
      response(h,error_flag,data); tick();
    end else begin
      #1; check(valid===0,"stray reply consumed on grant"); tick(); dgnt=0;
      repeat(delay_cycles) begin
        #1; check(dreq===0 && valid===0 && gnt===0,"duplicated transfer during response wait"); tick();
      end
      dv=(3'b1<<dev); de=error_flag ? dv:0;
      response(h,error_flag,data); tick();
    end
    dv=0; de=0; dgnt=0;
    addr[h]=a; wd[h]=w; be[h]=lanes; we[h]=wr; tests=tests+1;
  endtask
  task reject(input int h, input logic [31:0] a, input bit wr);
    req=3'b001<<h; addr[h]=a; we[h]=wr; take(h);
    check(dreq===0,"invalid request forwarded"); response(h,1,0);
    tick(); req=0; #1; check(valid===0,"error response repeated"); tests=tests+1;
  endtask
  initial begin
    req=0; we=0; addr=0; wd=0; be='1; dgnt=0; dv=0; de=0; dr=0;
    reset_bus();
    addr[0]=32'h10000010; addr[1]=32'h10000014; addr[2]=32'h10000018;
    we=3'b010; be[1]=4'b0110; wd[1]=32'hccbbaa77; req=3'b111;
    for(int i=0;i<18;i++) serve(i%3,1,i%4,i%3,0);
    $display("PASS 18 contested grants in order IF/data/DMA, masked writes and stable payload");
    req=3'b100; addr[2]=32'h20000000; serve(2,2,3,0,1);
    addr[2]=32'h00000080; serve(2,0,0,2,0);
    $display("PASS same-cycle device error and delayed ROM success");
    reject(1,32'h70000000,0); reject(2,32'h00000000,1);
    reject(0,32'h20000000,0); reject(1,32'h10000001,0); reject(0,32'h10000004,1);
    $display("PASS unmapped, ROM write, instruction IO, unaligned address and instruction write rejected locally");
    req=3'b010; addr[1]=32'h10000040; we[1]=0; take(1);
    reset_bus(); check(valid==0 && dreq==0,"stalled command survived reset");
    req=3'b010; take(1); dgnt=3'b010; tick(); dgnt=0;
    reset_bus(); dv=3'b010; #1; check(valid==0,"orphan response after reset"); dv=0;
    req=3'b100; addr[2]=32'h10000010; serve(2,1,1,1,0);
    $display("PASS reset before and after device grant, followed by fresh DMA request");
    $display("MORPHCORE_BUS_UNIT_PASS %0d completed transactions",tests);
    $finish;
  end
endmodule
