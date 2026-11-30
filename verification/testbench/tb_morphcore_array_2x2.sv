`timescale 1ns/1ps
module tb_morphcore_array_2x2;
  localparam logic [1:0] INT4=0, INT8=1, INT16=2;
  localparam logic [31:0] SEED=32'h50333321;
  localparam int RANDOM_TASKS=96;
  logic clk=0, rst_n=0, start_valid=0, in_valid=0, out_ready=0;
  logic [1:0] start_mode=0;
  logic [6:0] k_elements=0;
  logic [15:0] a_row0=0, a_row1=0, b_col0=0, b_col1=0;
  wire start_ready, in_ready, out_valid;
  wire signed [35:0] c00,c01,c10,c11;
  always #5 clk=~clk;
  morphcore_array_2x2 dut (.*);

  function automatic longint signed decode(input logic [15:0] v, input int w);
    longint signed raw;
    begin
      raw=longint'({1'b0,v}) & ((64'sd1<<w)-1);
      decode=(raw >= (64'sd1<<(w-1))) ? raw-(64'sd1<<w) : raw;
    end
  endfunction
  function automatic logic [31:0] advance(input logic [31:0] x);
    logic [31:0] t;
    begin
      t=x^(x<<13); t=t^(t>>17); advance=t^(t<<5);
    end
  endfunction
  function automatic bit descriptor_ok;
    case(start_mode)
      INT4: descriptor_ok=k_elements>=1 && k_elements<=64;
      INT8,INT16: descriptor_ok=k_elements>=1 && k_elements<=16;
      default: descriptor_ok=0;
    endcase
  endfunction

  int tick=0, remaining=0, next_input=0, output_due=0;
  int starts=0, inputs=0, presented=0, delivered=0, invalid=0;
  int reset_exec=0, reset_pending=0, stalls=0, busy_starts=0, bubbles=0;
  int tail_beats=0, next_start=0;
  int starts_mode [0:2];
  bit executing=0, pending=0, initialized=0, just_delivered=0;
  bit exp_sr, exp_ir, hs_start, hs_in, hs_out;
  logic [1:0] active_mode=0;
  longint signed sums [0:3], held [0:3];
  longint signed ar0,ar1,bc0,bc1;
  int lane, lanes, width, q;
  logic [15:0] pad_mask;

  function automatic bit model_input_ready(input int e);
    model_input_ready=executing && remaining>0 && e>=next_input;
  endfunction

  // Exact edge model from the MAC/PE interface contracts. A last launch
  // completes at the array after PE latency plus MAC and array capture.
  always @(posedge clk) begin
    tick=tick+1;
    exp_sr=rst_n && !executing && !pending && descriptor_ok();
    exp_ir=rst_n && model_input_ready(tick);
    if ({start_ready,in_ready} !== {exp_sr,exp_ir})
      $fatal(1,"pre edge=%0d mode=%b K=%0d left=%0d ready exp=%b%b got=%b%b",
             tick,start_mode,k_elements,remaining,exp_sr,exp_ir,start_ready,in_ready);
    if (initialized &&
        {out_valid,c00,c01,c10,c11} !==
        {pending,held[0][35:0],held[1][35:0],held[2][35:0],held[3][35:0]})
      $fatal(1,"Output changed outside rising edge: edge=%0d",tick);

    hs_start=start_valid && start_ready;
    hs_in=in_valid && in_ready;
    hs_out=out_valid && out_ready && rst_n;
    // Check each actual child handshake, not just the top-level broadcast.
    if ({(dut.g_cell[3].u_mac.in_valid && dut.g_cell[3].u_mac.in_ready),
         (dut.g_cell[2].u_mac.in_valid && dut.g_cell[2].u_mac.in_ready),
         (dut.g_cell[1].u_mac.in_valid && dut.g_cell[1].u_mac.in_ready),
         (dut.g_cell[0].u_mac.in_valid && dut.g_cell[0].u_mac.in_ready)} !== {4{hs_in}} ||
        {(dut.g_cell[3].u_mac.start_valid && dut.g_cell[3].u_mac.start_ready),
         (dut.g_cell[2].u_mac.start_valid && dut.g_cell[2].u_mac.start_ready),
         (dut.g_cell[1].u_mac.start_valid && dut.g_cell[1].u_mac.start_ready),
         (dut.g_cell[0].u_mac.start_valid && dut.g_cell[0].u_mac.start_ready)} !== {4{hs_start}})
      $fatal(1,"Split MAC handshake at edge=%0d mode=%b K=%0d",tick,active_mode,k_elements);

    if (rst_n && dut.mac_out_valid !== {4{output_due==tick}})
      $fatal(1,"Early, late or split MAC completion: edge=%0d due=%0d valid=%b",
             tick,output_due,dut.mac_out_valid);
    if (!rst_n) begin
      if (executing) reset_exec=reset_exec+1;
      if (pending) reset_pending=reset_pending+1;
      executing=0; pending=0; remaining=0; output_due=0; next_input=0;
      active_mode=0;
      for(q=0;q<4;q=q+1) begin sums[q]=0; held[q]=0; end
    end else begin
      if (pending && !out_ready) stalls=stalls+1;
      if ((executing || pending) && start_valid) busy_starts=busy_starts+1;
      if (!executing && !pending && start_valid && !descriptor_ok()) invalid=invalid+1;
      if (exp_ir && !in_valid) bubbles=bubbles+1;
      if (hs_out) begin pending=0; delivered=delivered+1; end
      if (output_due==tick) begin
        for(q=0;q<4;q=q+1) held[q]=sums[q];
        executing=0; pending=1; output_due=0; presented=presented+1;
      end
      if (hs_start) begin
        starts=starts+1; starts_mode[start_mode]=starts_mode[start_mode]+1;
        if (just_delivered) next_start=next_start+1;
        executing=1; remaining=int'(k_elements); active_mode=start_mode;
        next_input=tick+1;
        for(q=0;q<4;q=q+1) sums[q]=0;
      end
      if (hs_in) begin
        inputs=inputs+1;
        if(active_mode==INT4) begin
          lanes=(remaining<4)?remaining:4; width=4;
          if(lanes<4) begin
            tail_beats=tail_beats+1;
            pad_mask=16'hFFFF << (4*lanes);
            if (((a_row0|a_row1|b_col0|b_col1)&pad_mask) != pad_mask)
              $fatal(1,"Test stimulus did not poison every padding bit");
            // All four row/column buses must be masked, not just one operand.
            if (((dut.g_cell[0].u_mac.a|dut.g_cell[0].u_mac.b|
                  dut.g_cell[1].u_mac.a|dut.g_cell[1].u_mac.b|
                  dut.g_cell[2].u_mac.a|dut.g_cell[2].u_mac.b|
                  dut.g_cell[3].u_mac.a|dut.g_cell[3].u_mac.b)&pad_mask) !== 16'b0)
              $fatal(1,"Nonzero padding reached a MAC at edge=%0d",tick);
          end
        end else begin lanes=1; width=(active_mode==INT8)?8:16; end
        for(lane=0;lane<lanes;lane=lane+1) begin
          ar0=decode(a_row0>>(lane*width),width);
          ar1=decode(a_row1>>(lane*width),width);
          bc0=decode(b_col0>>(lane*width),width);
          bc1=decode(b_col1>>(lane*width),width);
          sums[0]=sums[0]+ar0*bc0; sums[1]=sums[1]+ar0*bc1;
          sums[2]=sums[2]+ar1*bc0; sums[3]=sums[3]+ar1*bc1;
        end
        remaining=remaining-lanes;
        next_input=tick+((active_mode==INT16)?5:2);
        if(remaining==0) output_due=next_input+1;
      end
    end
    just_delivered=hs_out;
    #1;
    exp_sr=rst_n && !executing && !pending && descriptor_ok();
    exp_ir=rst_n && model_input_ready(tick+1);
    if (((^{start_ready,in_ready,out_valid,c00,c01,c10,c11})===1'bx) ||
        {start_ready,in_ready,out_valid,c00,c01,c10,c11} !==
        {exp_sr,exp_ir,pending,held[0][35:0],held[1][35:0],held[2][35:0],held[3][35:0]} ||
        {(dut.c00<36'sd0),(dut.c01<36'sd0),(dut.c10<36'sd0),(dut.c11<36'sd0)} !==
        {(held[0]<0),(held[1]<0),(held[2]<0),(held[3]<0)})
      $fatal(1,"edge=%0d mode=%b left=%0d expect SR/IR/OV=%b%b%b C=%0d,%0d,%0d,%0d got=%b%b%b C=%0d,%0d,%0d,%0d",
             tick,active_mode,remaining,exp_sr,exp_ir,pending,held[0],held[1],held[2],held[3],
             start_ready,in_ready,out_valid,c00,c01,c10,c11);
    initialized=1;
  end

  task automatic step(input logic rn,sv,input logic [1:0] m,input logic [6:0] k,
                      input logic iv,ordy,input logic [15:0] ar,as_,bc,bd);
    begin
      @(negedge clk);
      rst_n=rn; start_valid=sv; start_mode=m; k_elements=k;
      in_valid=iv; out_ready=ordy;
      a_row0=ar; a_row1=as_; b_col0=bc; b_col1=bd;
      @(posedge clk); #2;
    end
  endtask
  task automatic idle(input bit ready);
    step(1,0,INT8,7'd16,0,ready,16'hCAFE,16'hBEEF,16'h1234,16'h5678);
  endtask
  task automatic begin_job(input logic [1:0] m,input int k);
    int n,prev_in;
    begin
      n=starts; prev_in=inputs;
      step(1,1,m,7'(k),1,0,16'hDEAD,16'hBEEF,16'h9999,16'h8888);
      if(starts!=n+1 || inputs!=prev_in)
        $fatal(1,"Descriptor/early input error: mode=%b K=%0d",m,k);
    end
  endtask
  task automatic submit(input logic [15:0] ar,as_,bc,bd);
    int n;
    begin
      n=inputs;
      while(inputs==n) step(1,1,INT4,7'd64,1,0,ar,as_,bc,bd);
    end
  endtask
  task automatic wait_result;
    while(!out_valid) step(1,1,INT8,7'd1,1,0,16'hFFFF,16'hFFFF,16'hFFFF,16'hFFFF);
  endtask
  task automatic release_result;
    int n;
    begin
      n=delivered;
      idle(1);
      if(delivered!=n+1) $fatal(1,"Expected one output handshake");
    end
  endtask

  logic [31:0] rng;
  task automatic exercise(input logic [1:0] m,input int k,input bit hold_output);
    int off,l,n;
    logic [15:0] x0,x1,y0,y1;
    begin
      begin_job(m,k);
      off=0;
      while(off<k) begin
        if(m==INT4) begin
          x0='1; x1='1; y0='1; y1='1;
          n=((k-off)<4)?k-off:4;
          for(l=0;l<n;l=l+1) begin
            rng=advance(rng);
            {x0[4*l+:4],x1[4*l+:4],y0[4*l+:4],y1[4*l+:4]}=rng[15:0];
          end
        end else begin
          n=1;
          rng=advance(rng); {x0,x1}=rng;
          rng=advance(rng); {y0,y1}=rng;
        end
        if(rng[0]) idle(0);
        submit(x0,x1,y0,y1);
        off=off+n;
      end
      wait_result();
      if(hold_output) idle(0);
      release_result();
    end
  endtask

  int i,base_delivered,base_inputs;
  logic [1:0] chosen;
  int kval;
  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0,dut);
    for(i=0;i<4;i=i+1) begin sums[i]=0; held[i]=0; end
    for(i=0;i<3;i=i+1) starts_mode[i]=0;
    if ($bits(dut.clk)!=1 || $bits(dut.rst_n)!=1 ||
        $bits(dut.start_valid)!=1 || $bits(dut.start_ready)!=1 ||
        $bits(dut.start_mode)!=2 || $bits(dut.k_elements)!=7 ||
        $bits(dut.in_valid)!=1 || $bits(dut.in_ready)!=1 ||
        $bits(dut.a_row0)!=16 || $bits(dut.a_row1)!=16 ||
        $bits(dut.b_col0)!=16 || $bits(dut.b_col1)!=16 ||
        $bits(dut.out_valid)!=1 || $bits(dut.out_ready)!=1 ||
        $bits(dut.c00)!=36 || $bits(dut.c01)!=36 || $bits(dut.c10)!=36 || $bits(dut.c11)!=36)
      $fatal(1,"Array port width mismatch");

    begin_job(INT8,2);
    submit(16'hAA01,16'hBB03,16'hCC05,16'hDD06);
    idle(0);
    submit(16'hEE02,16'hFF04,16'h9907,16'h8808);
    wait_result();
    if ({c00,c01,c10,c11} !== {36'd19,36'd22,36'd43,36'd50})
      $fatal(1,"INT8 literal mismatch C=%0d,%0d,%0d,%0d",c00,c01,c10,c11);
    repeat(3) step(1,1,INT16,7'd1,1,0,16'hFFFF,16'hFFFF,16'hFFFF,16'hFFFF);
    $display("INT8 2x2 C=[[ %0d, %0d ],[ %0d, %0d ]]; held for %0d rising edges",
             c00,c01,c10,c11,stalls);
    release_result();

    rng=SEED;
    exercise(INT4,1,0); exercise(INT4,3,0); exercise(INT4,4,0);
    exercise(INT4,5,0); exercise(INT4,63,0); exercise(INT4,64,0);
    exercise(INT8,1,0); exercise(INT8,16,0);
    exercise(INT16,1,0); exercise(INT16,16,0);
    $display("Directed boundaries passed: INT4 K=1/3/4/5/63/64; INT8/INT16 K=1/16");

    step(1,1,INT4,7'd0,1,1,0,0,0,0);
    step(1,1,INT4,7'd65,1,1,0,0,0,0);
    step(1,1,INT4,7'd127,1,1,0,0,0,0);
    step(1,1,INT8,7'd0,1,1,0,0,0,0);
    step(1,1,INT8,7'd17,1,1,0,0,0,0);
    step(1,1,INT16,7'd0,1,1,0,0,0,0);
    step(1,1,INT16,7'd17,1,1,0,0,0,0);
    step(1,1,2'b11,7'd1,1,1,0,0,0,0);

    begin_job(INT16,2);
    submit(16'h8000,16'h7788,16'h8800,16'h8000);
    idle(0);
    step(0,1,INT8,7'd1,1,1,0,0,0,0);
    begin_job(INT8,1);
    submit(16'h0002,16'h0003,16'h0004,16'h0007);
    wait_result();
    idle(0);
    step(0,1,INT4,7'd1,1,0,0,0,0,0);
    exercise(INT4,5,1);

    base_delivered=delivered; base_inputs=inputs;
    for(i=0;i<RANDOM_TASKS;i=i+1) begin
      rng=advance(rng);
      chosen=2'(i%3);
      kval=(chosen==INT4)?1+int'(rng[5:0]):1+int'(rng[3:0]);
      exercise(chosen,kval,rng[8]);
    end
    repeat(6) idle(1);
    if (delivered-base_delivered!=RANDOM_TASKS || reset_exec!=1 || reset_pending!=1 ||
        invalid!=8 || presented!=delivered+reset_pending || starts!=presented+reset_exec ||
        executing || pending || stalls<4 || busy_starts==0 || bubbles==0 ||
        tail_beats<5 || next_start==0)
      $fatal(1,"Incomplete test: starts=%0d presented=%0d delivered=%0d invalid=%0d",
             starts,presented,delivered,invalid);
    $display("random seed=%08h tasks=%0d beats=%0d (32 tasks per mode)",
             SEED,delivered-base_delivered,inputs-base_inputs);
    $display("MORPHCORE_ARRAY_2X2 TEST PASSED: starts=%0d presented=%0d delivered=%0d beats=%0d invalid=%0d reset_exec=%0d reset_pending=%0d stalls=%0d busy_starts=%0d bubbles=%0d tail_beats=%0d next_start=%0d mode_starts=%0d/%0d/%0d",
             starts,presented,delivered,inputs,invalid,reset_exec,reset_pending,
             stalls,busy_starts,bubbles,tail_beats,next_start,
             starts_mode[0],starts_mode[1],starts_mode[2]);
    $finish;
  end
  initial begin
    #300000;
    $fatal(1,"Array timeout edge=%0d mode=%b left=%0d",tick,active_mode,remaining);
  end
endmodule
