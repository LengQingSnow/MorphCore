`timescale 1ns/1ps
module tb_reconfigurable_pe_multicycle;
  localparam logic [1:0] INT4=2'b00, INT8=2'b01, INT16=2'b10, RESERVED=2'b11;
  localparam logic [31:0] SEED = 32'h4D4F5250;
  localparam int RANDOM_COUNT = 1024;
  logic clk=0, rst_n=0, in_valid=0;
  logic [15:0] a=0, b=0;
  logic [1:0] mode=0;
  wire in_ready, out_valid;
  wire signed [31:0] result;
  always #5 clk = ~clk;

  reconfigurable_pe_multicycle dut (
    .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .a(a), .b(b), .mode(mode),
    .in_ready(in_ready), .out_valid(out_valid), .result(result)
  );

  function automatic int decode(input int unsigned bits, width);
    decode = (bits >= (32'd1 << (width-1))) ?
             int'(bits) - (32'sd1 << width) : int'(bits);
  endfunction

  function automatic int reference_pe(input logic [1:0] m, input logic [15:0] av, bv);
    int k, sum;
    begin
      sum = 0;
      case (m)
        INT4:
          for (k=0; k<4; k=k+1)
            sum = sum + decode({28'b0,av[4*k +: 4]},4) *
                        decode({28'b0,bv[4*k +: 4]},4);
        INT8: sum = decode({24'b0,av[7:0]},8) * decode({24'b0,bv[7:0]},8);
        INT16: sum = decode({16'b0,av},16) * decode({16'b0,bv},16);
        default: sum = 0;
      endcase
      reference_pe = sum;
    end
  endfunction

  function automatic logic [31:0] next_random(input logic [31:0] state);
    logic [31:0] x;
    begin
      x = state ^ (state << 13);
      x = x ^ (x >> 17);
      next_random = x ^ (x << 5);
    end
  endfunction

  // Interface-only scoreboard: one pending request with a due-edge countdown.
  int remaining=0, expected_product=0, held_result=0, cycle_count=0;
  int accepted=0, canceled=0, blocked=0, next_edge_accepts=0;
  int delivered [0:3];
  logic [1:0] saved_mode;
  logic [15:0] saved_a, saved_b;
  bit initialized=0, expected_valid=0, expected_ready;

  always @(posedge clk) begin
    cycle_count = cycle_count + 1;
    expected_ready = rst_n && (remaining == 0);
    if (in_ready !== expected_ready)
      $fatal(1, "pre-edge ready cycle=%0d reset_n=%b mode=%b a=%h b=%h expected=%b got=%b",
             cycle_count, rst_n, mode, a, b, expected_ready, in_ready);
    if (initialized && (result !== held_result || out_valid !== expected_valid))
      $fatal(1, "result/valid changed before rising edge cycle=%0d mode=%b a=%h b=%h",
             cycle_count, mode, a, b);
    if (!rst_n) begin
      if (remaining != 0) canceled = canceled + 1;
      remaining = 0;
      held_result = 0;
      expected_valid = 0;
    end else if (remaining != 0) begin
      if (in_valid) blocked = blocked + 1;
      remaining = remaining - 1;
      expected_valid = (remaining == 0);
      if (expected_valid) begin
        held_result = expected_product;
        delivered[saved_mode] = delivered[saved_mode] + 1;
      end
    end else begin
      if (in_valid && in_ready) begin
        if (expected_valid) next_edge_accepts = next_edge_accepts + 1;
        saved_mode = mode;
        saved_a = a;
        saved_b = b;
        expected_product = reference_pe(mode,a,b);
        remaining = (mode == INT16) ? 4 : 1;
        accepted = accepted + 1;
      end
      expected_valid = 0;
    end
    expected_ready = rst_n && (remaining == 0);
    #1;
    if (((^{in_ready,out_valid,result}) === 1'bx) ||
        in_ready !== expected_ready || out_valid !== expected_valid ||
        result !== held_result || (dut.result < 32'sd0) !== (held_result < 0))
      $fatal(1, "cycle=%0d job=%b %h*%h input=%b %h*%h expected ready/valid/data=%b/%b/%h got=%b/%b/%h",
             cycle_count, saved_mode, saved_a, saved_b, mode, a, b,
             expected_ready, expected_valid, held_result, in_ready, out_valid, result);
    initialized = 1;
  end

  task automatic step(input logic reset_n, v, input logic [1:0] m,
                      input logic [15:0] av, bv);
    begin
      @(negedge clk);
      rst_n=reset_n; in_valid=v; mode=m; a=av; b=bv;
      @(posedge clk);
      #2;
    end
  endtask

  task automatic idle;
    step(1,0,RESERVED,16'h1234,16'h5678);
  endtask

  task automatic literal_result(input logic [31:0] bits);
    if (out_valid !== 1'b1 || result !== bits)
      $fatal(1, "literal mismatch job=%b %h*%h expected=%h got valid/data=%b/%h",
             saved_mode,saved_a,saved_b,bits,out_valid,result);
  endtask

  task automatic trace_intermediate(input int edge_num, sum);
    begin
      if (dut.acc_q !== sum || out_valid !== 1'b0)
        $fatal(1, "E%0d INT16 FFE5*001D expected acc=%0d valid=0 got=%0d/%b",
               edge_num,sum,dut.acc_q,out_valid);
      $display("INT16 FFE5*001D E%0d acc=%0d out_valid=%b in_ready=%b result=%08h",
               edge_num,dut.acc_q,out_valid,in_ready,result);
    end
  endtask

  task automatic send_int16(input logic [15:0] av,bv);
    begin
      step(1,1,INT16,av,bv);
      repeat (4) idle();
    end
  endtask

  int i, random_start, completed;
  logic [31:0] rng;
  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0,clk,rst_n,in_valid,a,b,mode,in_ready,out_valid,result);
    // Dump the full elaborated DUT hierarchy for the Brick instance audit.
    $dumpvars(0,dut);
    for (i=0; i<4; i=i+1) delivered[i]=0;
    if ($bits(dut.clk)!=1 || $bits(dut.rst_n)!=1 || $bits(dut.in_valid)!=1 ||
        $bits(dut.in_ready)!=1 || $bits(dut.out_valid)!=1 || $bits(dut.a)!=16 ||
        $bits(dut.b)!=16 || $bits(dut.mode)!=2 || $bits(dut.result)!=32)
      $fatal(1,"PE port width mismatch");

    step(1,1,INT16,16'hFFE5,16'h001D); trace_intermediate(0,0);
    idle(); trace_intermediate(1,145);
    idle(); trace_intermediate(2,6641);
    idle(); trace_intermediate(3,118001);
    idle(); literal_result(32'hFFFFFCF1);
    $display("INT16 FFE5*001D E4 result=%08h (%0d) out_valid=%b in_ready=%b",
             result,result,out_valid,in_ready);

    send_int16(16'h8000,16'h8000); literal_result(32'h40000000);
    send_int16(16'h8000,16'h7FFF); literal_result(32'hC0008000);
    $display("INT16 extremes passed: 40000000 C0008000");
    rng=SEED;
    random_start=delivered[INT16];
    for(i=0;i<RANDOM_COUNT;i=i+1) begin
      rng=next_random(rng);
      send_int16(rng[31:16],rng[15:0]);
    end
    if (delivered[INT16]-random_start != RANDOM_COUNT)
      $fatal(1,"Incomplete INT16 random sweep");
    $display("INT16 random seed=%08h passed=%0d",SEED,delivered[INT16]-random_start);

    // Next requests are accepted immediately after the prior completion edge.
    step(1,1,INT4,16'h8888,16'h8888);
    idle(); literal_result(32'h00000100);
    step(1,1,INT8,16'hAA80,16'h5580);
    idle(); literal_result(32'h00004000);
    step(1,1,INT4,16'h8888,16'h7777);
    idle(); literal_result(32'hFFFFFF20);
    step(1,1,INT16,16'hFEDC,16'h1234);
    // Stable request starts while busy; no handshake until after E4.
    repeat (5) step(1,1,INT8,16'hAAE5,16'h551D);
    idle(); literal_result(32'hFFFFFCF1);
    step(1,1,RESERVED,16'hFFFF,16'hFFFF);
    idle(); literal_result(32'h00000000);
    $display("Mixed-mode handshake and INT4/INT8/reserved literals passed");

    // Seed a nonzero result so synchronous clearing is observable.
    step(1,1,INT4,16'h1111,16'h2222);
    idle(); literal_result(32'd8);
    step(1,1,INT16,16'h1234,16'hABCD);
    idle();
    step(0,1,INT8,16'h0080,16'h0080);
    if (dut.acc_q !== 32'sd0) $fatal(1,"Reset did not clear INT16 accumulator");
    step(1,1,INT4,16'h1234,16'h4321);
    idle(); literal_result(32'd20);
    repeat (4) idle();
    completed=delivered[0]+delivered[1]+delivered[2]+delivered[3];
    if (delivered[0]!=4 || delivered[1]!=2 || delivered[2]!=1028 ||
        delivered[3]!=1 || canceled!=1 || blocked!=4 ||
        next_edge_accepts==0 || accepted!=completed+canceled || remaining!=0)
      $fatal(1,"Coverage/count mismatch accepted=%0d completed=%0d canceled=%0d blocked=%0d next=%0d",
             accepted,completed,canceled,blocked,next_edge_accepts);
    $display("RECONFIGURABLE_PE_MULTICYCLE TEST PASSED: accepted=%0d completed=%0d canceled=%0d INT4=%0d INT8=%0d INT16=%0d reserved=%0d busy_wait_edges=%0d next_edge_accepts=%0d",
             accepted,completed,canceled,delivered[0],delivered[1],delivered[2],
             delivered[3],blocked,next_edge_accepts);
    $finish;
  end
  initial begin
    #60000;
    $fatal(1,"PE timeout: mode=%b a=%h b=%h",mode,a,b);
  end
endmodule
