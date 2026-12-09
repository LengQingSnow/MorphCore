module tb_peripherals;
  localparam [31:0] U=32'h20000000,G=32'h20001000,T=32'h20002000,
                    I=32'h20003000,D=32'h30000000;
  logic clk=0, rst=0, req=0, wr=0, rx=1, ndone=0, ready=1, busy=0, done=0, de=0;
  logic [31:0] addr=0, wdata=0;
  logic [3:0] be=0;
  logic [7:0] gpio=0;
  wire gnt, valid, err, tx, tirq, eirq, start;
  wire [7:0] pins;
  wire [31:0] rdata, src, dst, words;
  always #5 clk=~clk;
  morphcore_peripherals dut(.clk_i(clk),.rst_ni(rst),.req_i(req),.we_i(wr),.addr_i(addr),
    .wdata_i(wdata),.be_i(be),.gnt_o(gnt),.valid_o(valid),.err_o(err),.rdata_o(rdata),
    .uart_rx_i(rx),.uart_tx_o(tx),.gpio_i(gpio),.gpio_o(pins),
    .timer_irq_o(tirq),.external_irq_o(eirq),.npu_done_i(ndone),.dma_ready_i(ready),
    .dma_busy_i(busy),.dma_done_i(done),.dma_error_i(de),.dma_start_o(start),
    .dma_src_o(src),.dma_dst_o(dst),.dma_words_o(words));
  integer checks=0, accepted=0, replied=0, starts=0, tx_frames=0;
  reg [7:0] serial_out;
  task automatic check(input logic good, input string name);
    if (good !== 1'b1) $fatal(1,"FAIL %s @ %0t",name,$time);
    checks=checks+1;
  endtask
  always @(posedge clk) if (rst) begin
    if (req && gnt) accepted=accepted+1;
    if (valid) replied=replied+1;
    if (start) starts=starts+1;
  end
  task automatic access(input bit write, input [31:0] a, data, input [3:0] lanes,
                        input bit expected_error, output logic [31:0] result);
    @(negedge clk); req=1; wr=write; addr=a; wdata=data; be=lanes;
    #1; check(gnt && !valid,"request grant");
    @(posedge clk); #1; check(valid && err==expected_error,"registered reply/error");
    result=rdata;
    if (expected_error || write) check(result==0,"no payload on write/error");
    @(negedge clk); req=0;
    @(posedge clk); #1; check(!valid && !err,"reply exactly once");
  endtask
  task automatic write32(input [31:0] a,v);
    logic [31:0] dummy;
    access(1,a,v,4'hf,0,dummy);
  endtask
  task automatic read_is(input [31:0] a,v);
    logic [31:0] value;
    access(0,a,0,4'hf,0,value); check(value==v,"readback");
  endtask
  // Independent wire decoder samples the bit centers; no read of internal UART state.
  always @(negedge tx) if (rst) begin
    #40; check(!tx,"TX start bit");
    for (int n=0;n<8;n++) begin #80; serial_out[n]=tx; end
    #80; check(tx,"TX stop bit"); tx_frames=tx_frames+1;
  end
  task automatic serial_in(input [7:0] data, input bit stop);
    @(negedge clk); rx=0; repeat(8) @(negedge clk);
    for (int n=0;n<8;n++) begin rx=data[n]; repeat(8) @(negedge clk); end
    rx=stop; repeat(8) @(negedge clk); rx=1; repeat(8) @(negedge clk);
  endtask
  logic [31:0] v;
  initial begin
    repeat(3) @(negedge clk); rst=1;
    read_is(U+12,868); read_is(U+8,1);
    access(1,U+12,3,15,1,v); access(1,U+12,32'h10000,15,1,v);
    write32(U+12,8); read_is(U+12,8);
    access(0,U,0,15,1,v); access(0,U+4,0,15,1,v);
    access(1,U,32'hff00,4'b0010,1,v);
    write32(U,32'ha5);
    access(1,U,32'h01,15,1,v); access(1,U+12,7,15,1,v);
    wait(tx_frames==1); check(serial_out==8'ha5,"TX actual payload"); repeat(6) @(negedge clk);
    write32(U,32'h5a); wait(tx_frames==2); check(serial_out==8'h5a,"second TX frame"); repeat(6) @(negedge clk);
    fork
      serial_in(8'h96,1);
      begin repeat(12) @(negedge clk); read_is(U+8,17); access(1,U+12,7,15,1,v); end
    join
    read_is(U+8,3); access(0,U+4,0,4'h2,1,v); read_is(U+4,8'h96);
    read_is(U+8,1);
    serial_in(8'hc3,1); serial_in(8'h59,1); read_is(U+8,7); read_is(U+4,8'hc3);
    write32(U+8,4); read_is(U+8,1);
    serial_in(8'h81,0); read_is(U+8,9); write32(U+8,8); read_is(U+8,1);
    $display("PASS UART pin-level 8N1 TX/RX, busy, illegal divider, overrun, framing and W1C flags");
    write32(G,8'ha5); access(1,G,32'hff00,4'b0010,0,v); read_is(G,8'ha5);
    check(pins==8'ha5,"GPIO pins"); gpio=8'h96; repeat(3) @(negedge clk); read_is(G+4,8'h96);
    access(1,G+4,0,15,1,v); access(0,G+1,0,15,1,v); access(0,G+8,0,15,1,v);
    $display("PASS GPIO synchronized input, output byte enable and illegal addresses");
    write32(T,32'hfffffffc); write32(T+4,1); write32(T+8,3);
    repeat(8) @(negedge clk); check(tirq,"timer compare across wrap");
    read_is(T+12,1); write32(T+8,0); check(!tirq,"timer irq masking");
    write32(T+12,1); read_is(T+12,0);
    access(0,T,0,15,0,v); begin reg [31:0] saved; saved=v; repeat(3) @(negedge clk); read_is(T,saved); end
    access(1,T+8,8,15,1,v);
    $display("PASS timer wraps, compare match, stop, interrupt mask and sticky W1C");
    ndone=1; done=1; @(posedge clk); #1; check(!eirq,"masked interrupt recorded"); read_is(I,5);
    write32(I+4,7); check(eirq,"enabled pending interrupt"); write32(I,1); read_is(I,4);
    write32(I,4); repeat(3) @(negedge clk); check(!eirq,"level held does not re-trigger");
    done=0; ndone=0; @(negedge clk); de=1; @(posedge clk); #1; read_is(I,2);
    de=0; @(negedge clk); // Deliver the next NPU edge on the W1C request.
    @(negedge clk); req=1; wr=1; addr=I; wdata=6; be=15; ndone=1;
    @(posedge clk); #1; check(valid && !err,"W1C response"); @(negedge clk); req=0;
    @(posedge clk); #1; read_is(I,4); write32(I,4); ndone=0;
    $display("PASS IRQ rise latch, enable, W1C, new-event wins and no repeated held-level IRQ");
    write32(D,32'h12345678); access(1,D,32'h00aa0000,4'b0100,0,v); read_is(D,32'h12aa5678);
    write32(D+4,32'h10000800); write32(D+8,32'd64);
    check(src==32'h12aa5678 && dst==32'h10000800 && words==64,"DMA descriptor pins");
    access(1,D+12,1,4'b0010,0,v); check(starts==0,"masked start");
    write32(D+12,1); check(starts==1,"one start pulse"); busy=1; ready=0; done=0;
    read_is(D+16,1); access(1,D+12,1,15,1,v); access(1,D+8,32'd11,15,1,v);
    check(starts==1 && words==64,"duplicate start and busy write rejected");
    busy=0; ready=1; done=1; read_is(D+16,2); access(1,D+16,0,15,1,v);
    done=0; de=1; read_is(D+16,4); de=0;
    $display("PASS DMA descriptor locking, masks, exactly one START and status bits");
    check(accepted==replied,"accepted equals responded");
    $display("MORPHCORE_PERIPHERALS_PASS transactions=%0d checks=%0d",accepted,checks);
    $finish;
  end
  initial begin #50000; $fatal(1,"watchdog"); end
endmodule
