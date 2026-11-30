`timescale 1ns/1ps
module tb_morphcore_mac;
  localparam logic [1:0] INT4=0, INT8=1, INT16=2;
  localparam logic [31:0] SEED=32'h4D414331;
  localparam int RANDOM_TASKS=128;
  logic clk=0, rst_n=0, start_valid=0, in_valid=0;
  logic [1:0] start_mode=0;
  logic [4:0] term_count=0;
  logic [15:0] a=0, b=0;
  wire start_ready, in_ready, out_valid;
  wire signed [35:0] result;
  always #5 clk=~clk;
  morphcore_mac dut (.*);

  function automatic longint signed decode(input int unsigned raw, width);
    decode = (raw >= (32'd1 << (width-1))) ?
             longint'(raw) - (64'sd1 << width) : longint'(raw);
  endfunction

  function automatic longint signed product_ref(input logic [1:0] m,
                                                input logic [15:0] av,bv);
    integer k;
    begin
      product_ref=0;
      case (m)
        INT4: for(k=0;k<4;k=k+1)
          product_ref=product_ref+decode({28'b0,av[4*k+:4]},4)*
                                  decode({28'b0,bv[4*k+:4]},4);
        INT8:  product_ref=decode({24'b0,av[7:0]},8)*decode({24'b0,bv[7:0]},8);
        INT16: product_ref=decode({16'b0,av},16)*decode({16'b0,bv},16);
        default: $fatal(1,"Invalid mode in model: %b",m);
      endcase
    end
  endfunction

  function automatic logic [31:0] advance(input logic [31:0] x);
    logic [31:0] t;
    begin
      t=x^(x<<13); t=t^(t>>17); advance=t^(t<<5);
    end
  endfunction

  int edge_id=0, due=0, goal=0, sent=0, retired=0;
  int starts=0, outputs=0, aborted=0, items=0, products=0, discarded=0;
  int overlap=0, full_extra=0, busy_start=0, rejected=0, bubbles=0;
  int after_output_start=0;
  bit active=0, expected_valid=0, initialized=0;
  bit exp_start, exp_in, take_start, take_item, take_product;
  logic [1:0] task_mode=0;
  logic [15:0] pending_a=0, pending_b=0;
  longint signed pending_product=0, ref_sum=0, held=0;

  function automatic bit legal_start;
    legal_start=(start_mode!=2'b11 && term_count>=5'd1 && term_count<=5'd16);
  endfunction

  function automatic bit item_ready_at(input int e);
    item_ready_at=active && sent<goal && (due==0 || due==e);
  endfunction

  // Independent timing model: a PE launch schedules a MAC consumption
  // 2 edges later for short modes, or 5 edges later for INT16.
  always @(posedge clk) begin
    edge_id=edge_id+1;
    exp_start=rst_n && !active && legal_start();
    exp_in=rst_n && item_ready_at(edge_id);
    if (start_ready !== exp_start || in_ready !== exp_in)
      $fatal(1,"pre-edge %0d mode=%b K=%0d a=%h b=%h ready exp=%b%b got=%b%b",
             edge_id,start_mode,term_count,a,b,exp_start,exp_in,start_ready,in_ready);
    if (initialized && (out_valid !== expected_valid || result !== held[35:0]))
      $fatal(1,"Output changed before edge %0d mode=%b pending=%h*%h",
             edge_id,task_mode,pending_a,pending_b);
    take_start=start_valid && start_ready;
    take_item=in_valid && in_ready;
    take_product=(due==edge_id);
    if (take_start && expected_valid) after_output_start=after_output_start+1;
    expected_valid=0;
    if (!rst_n) begin
      if (active) begin
        aborted=aborted+1;
        discarded=discarded+(sent-retired);
      end
      active=0; due=0; goal=0; sent=0; retired=0;
      task_mode=0; pending_product=0; ref_sum=0; held=0;
    end else begin
      if (dut.pe_out_valid !== take_product ||
          (take_product && dut.pe_result !== pending_product[31:0]))
        $fatal(1,"PE response edge=%0d mode=%b a=%h b=%h exp valid/value=%b/%0d got=%b/%0d",
               edge_id,task_mode,pending_a,pending_b,take_product,pending_product,
               dut.pe_out_valid,dut.pe_result);
      if (start_valid && active) busy_start=busy_start+1;
      if (start_valid && !active && !legal_start()) rejected=rejected+1;
      if (active && sent==goal && in_valid) full_extra=full_extra+1;
      if (exp_in && !in_valid) bubbles=bubbles+1;
      if (take_product && take_item) overlap=overlap+1;
      if (take_start) begin
        starts=starts+1; active=1; goal=int'(term_count);
        task_mode=start_mode; sent=0; retired=0; ref_sum=0;
      end
      // Retire the previous operands before a same-edge launch overwrites them.
      if (take_product) begin
        due=0; retired=retired+1; products=products+1;
        ref_sum=ref_sum+pending_product;
        if (retired==goal) begin
          held=ref_sum; expected_valid=1; active=0;
        end
      end
      if (take_item) begin
        sent=sent+1; items=items+1;
        pending_a=a; pending_b=b;
        pending_product=product_ref(task_mode,a,b);
        due=edge_id+((task_mode==INT16)?5:2);
      end
    end
    #1;
    exp_start=rst_n && !active && legal_start();
    exp_in=rst_n && item_ready_at(edge_id+1);
    if (((^{start_ready,in_ready,out_valid,result}) === 1'bx) ||
        start_ready !== exp_start || in_ready !== exp_in ||
        out_valid !== expected_valid || result !== held[35:0] ||
        (dut.result < 36'sd0) !== (held<0) || dut.acc_q !== ref_sum[35:0])
      $fatal(1,"edge=%0d mode=%b a=%h b=%h sent/retired/K=%0d/%0d/%0d expected SR/IR/OV/result/acc=%b/%b/%b/%09h/%09h got=%b/%b/%b/%09h/%09h",
             edge_id,task_mode,pending_a,pending_b,sent,retired,goal,
             exp_start,exp_in,expected_valid,held[35:0],ref_sum[35:0],
             start_ready,in_ready,out_valid,result,dut.acc_q);
    if (out_valid) outputs=outputs+1;
    initialized=1;
  end

  task automatic step(input logic reset_n, sv, input logic [1:0] m,
                      input logic [4:0] k, input logic iv,
                      input logic [15:0] av,bv);
    begin
      @(negedge clk);
      rst_n=reset_n; start_valid=sv; start_mode=m; term_count=k;
      in_valid=iv; a=av; b=bv;
      @(posedge clk); #2;
    end
  endtask

  task automatic begin_task(input logic [1:0] m,input logic [4:0] k);
    int old_starts,old_items;
    begin
      old_starts=starts; old_items=items;
      // Valid term on the start edge must not be accepted.
      step(1,1,m,k,1,16'hDEAD,16'hBEEF);
      if(starts!=old_starts+1 || items!=old_items)
        $fatal(1,"Task start/early input error: mode=%b K=%0d",m,k);
    end
  endtask

  task automatic submit(input logic [15:0] av,bv);
    int old_items;
    begin
      old_items=items;
      // Keep a competing, otherwise legal start and altered mode/length
      // visible while the active task consumes its own latched configuration.
      while(items==old_items) step(1,1,INT4,5'd1,1,av,bv);
    end
  endtask

  task automatic idle;
    step(1,0,INT8,5'd16,0,16'hABCD,16'h1234);
  endtask

  task automatic drain(input bit drive_extra);
    while(!out_valid) begin
      if(drive_extra) step(1,1,INT8,5'd2,1,16'hFFFF,16'hFFFF);
      else idle();
    end
  endtask

  task automatic literal_result(input logic [35:0] expected_bits);
    if(out_valid !== 1'b1 || result !== expected_bits)
      $fatal(1,"Literal mode=%b a=%h b=%h expected=%09h got=%09h valid=%b",
             task_mode,pending_a,pending_b,expected_bits,result,out_valid);
  endtask

  int i,j,k,bin_id,random_start,random_items_start,bins_hit;
  logic [1:0] chosen_mode;
  logic [31:0] rng;
  bit seen_bin [0:2][1:16];
  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0,dut);
    if ($bits(dut.clk)!=1 || $bits(dut.rst_n)!=1 ||
        $bits(dut.start_valid)!=1 || $bits(dut.start_ready)!=1 ||
        $bits(dut.start_mode)!=2 || $bits(dut.term_count)!=5 ||
        $bits(dut.in_valid)!=1 || $bits(dut.in_ready)!=1 ||
        $bits(dut.a)!=16 || $bits(dut.b)!=16 ||
        $bits(dut.out_valid)!=1 || $bits(dut.result)!=36)
      $fatal(1,"MAC port width mismatch");

    begin_task(INT16,5'd2);
    submit(16'h8000,16'h8000);
    submit(16'h8000,16'h8000);
    if(dut.acc_q !== 36'h040000000 || out_valid !== 1'b0 || overlap!=1)
      $fatal(1,"First term/overlap mismatch acc=%09h overlap=%0d",dut.acc_q,overlap);
    $display("INT16 K=2 first accumulation=%0d (0x%09h)",dut.acc_q,dut.acc_q);
    drain(1); literal_result(36'h080000000);
    $display("INT16 K=2 final=%0d (0x%09h)",result,result);

    begin_task(INT16,5'd16);
    repeat(16) submit(16'h8000,16'h8000);
    drain(1); literal_result(36'h400000000);
    $display("INT16 K=16 final=%0d (0x%09h)",result,result);

    begin_task(INT8,5'd1);
    repeat(2) idle();
    submit(16'hAAE5,16'h551D);
    drain(1); literal_result(-36'sd783);
    begin_task(INT4,5'd2);
    submit(16'h8888,16'h7777);
    idle();
    submit(16'h8888,16'h7777);
    drain(0); literal_result(-36'sd448);

    // Exhaust invalid lengths and rejected mode 11 with otherwise legal K.
    step(1,1,INT4,0,1,16'hFFFF,16'hFFFF);
    for(i=17;i<=31;i=i+1) step(1,1,INT16,5'(i),1,16'hFFFF,16'hFFFF);
    for(i=1;i<=16;i=i+1) step(1,1,2'b11,5'(i),1,16'hFFFF,16'hFFFF);

    begin_task(INT16,5'd3);
    submit(16'h8000,16'h8000);
    submit(16'h8000,16'h8000);
    if (dut.acc_q !== 36'h040000000)
      $fatal(1,"Reset setup did not accumulate first product");
    step(0,1,INT8,5'd1,1,16'h0080,16'h0080);
    begin_task(INT4,5'd1);
    submit(16'h1234,16'h4321);
    drain(0); literal_result(36'd20);
    repeat(5) idle();

    rng=SEED;
    random_start=outputs; random_items_start=items;
    for(i=0;i<RANDOM_TASKS;i=i+1) begin
      rng=advance(rng);
      bin_id=(i<48) ? ((i*13)%48) : int'(rng%32'd48);
      chosen_mode=2'(bin_id%3); k=bin_id/3+1;
      begin_task(chosen_mode,5'(k));
      for(j=0;j<k;j=j+1) begin
        rng=advance(rng);
        if(rng[0]) idle();
        submit(rng[31:16],rng[15:0]);
      end
      drain(rng[1]);
      seen_bin[chosen_mode][k]=1;
    end

    bins_hit=0;
    for(i=0;i<3;i=i+1)
      for(j=1;j<=16;j=j+1)
        if (seen_bin[i][j]) bins_hit=bins_hit+1;
    if (bins_hit!=48 || outputs-random_start!=RANDOM_TASKS ||
        starts!=outputs+1 || aborted!=1 || rejected!=32 ||
        discarded!=1 || items!=products+discarded || active || due!=0 ||
        overlap==0 || full_extra==0 || busy_start==0 || bubbles==0 ||
        after_output_start==0)
      $fatal(1,"Incomplete test starts=%0d outputs=%0d aborted=%0d items=%0d products=%0d discarded=%0d rejected=%0d bins=%0d",
             starts,outputs,aborted,items,products,discarded,rejected,bins_hit);
    $display("random seed=%08h tasks=%0d terms=%0d mode/length bins=%0d",
             SEED,outputs-random_start,items-random_items_start,bins_hit);
    $display("MORPHCORE_MAC TEST PASSED: starts=%0d outputs=%0d aborted=%0d terms_in=%0d pe_consumed=%0d discarded=%0d rejected=%0d overlap=%0d full_extra=%0d busy_start=%0d bubbles=%0d next_edge_starts=%0d",
             starts,outputs,aborted,items,products,discarded,rejected,
             overlap,full_extra,busy_start,bubbles,after_output_start);
    $finish;
  end
  initial begin
    #300000;
    $fatal(1,"MAC test timeout edge=%0d mode=%b K=%0d a=%h b=%h",
           edge_id,task_mode,goal,a,b);
  end
endmodule
