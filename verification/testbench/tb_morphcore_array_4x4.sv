`timescale 1ns/1ps
module tb_morphcore_array_4x4;
  localparam logic [1:0] INT4=0, INT8=1, INT16=2;
  localparam logic [31:0] SEED=32'h50333321;
  localparam int RANDOM_TASKS=96;
  logic clk=0, rst_n=0, start_valid=0, in_valid=0, out_ready=0;
  logic [1:0] start_mode=0;
  logic [6:0] k_elements=0;
  logic [63:0] a_rows=0,b_cols=0;
  wire start_ready,in_ready,out_valid;
  wire [575:0] c_tile;
  wire new_sr,new_ir,new_ov,old_sr,old_ir,old_ov;
  wire [143:0] new_tile,old_tile;
  int cross_samples=0;
  always #5 clk=~clk;
  morphcore_array_4x4 dut (.*);
  morphcore_array #(.DIM(2)) u_dim2 (
    .clk(clk),.rst_n(rst_n),.start_valid(start_valid),.start_ready(new_sr),
    .start_mode(start_mode),.k_elements(k_elements),.in_valid(in_valid),
    .in_ready(new_ir),.a_rows(a_rows[31:0]),.b_cols(b_cols[31:0]),
    .out_valid(new_ov),.out_ready(out_ready),.c_tile(new_tile)
  );
  morphcore_array_2x2 u_old (
    .clk(clk),.rst_n(rst_n),.start_valid(start_valid),.start_ready(old_sr),
    .start_mode(start_mode),.k_elements(k_elements),.in_valid(in_valid),
    .in_ready(old_ir),.a_row0(a_rows[15:0]),.a_row1(a_rows[31:16]),
    .b_col0(b_cols[15:0]),.b_col1(b_cols[31:16]),.out_valid(old_ov),
    .out_ready(out_ready),.c00(old_tile[0+:36]),.c01(old_tile[36+:36]),
    .c10(old_tile[72+:36]),.c11(old_tile[108+:36])
  );
  task automatic cross_check;
    begin
      if ((^{new_sr,new_ir,new_ov,new_tile,old_sr,old_ir,old_ov,old_tile})===1'bx ||
          {new_sr,new_ir,new_ov,new_tile} !== {old_sr,old_ir,old_ov,old_tile})
        $fatal(1,"DIM=2 mismatch time=%0t new=%b%b%b/%h old=%b%b%b/%h",
               $time,new_sr,new_ir,new_ov,new_tile,old_sr,old_ir,old_ov,old_tile);
      cross_samples=cross_samples+1;
    end
  endtask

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
  longint signed sums [0:15], held [0:15];
  longint signed av,bv;
  logic [575:0] held_bits;
  int lane, lanes, width, q, r, c;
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
    if (initialized) begin
      cross_check();
      if ({out_valid,c_tile} !== {pending,held_bits})
        $fatal(1,"4x4 output changed before rising edge: edge=%0d",tick);
    end

    hs_start=start_valid && start_ready;
    hs_in=in_valid && in_ready;
    hs_out=out_valid && out_ready && rst_n;
    if (rst_n && dut.u_array.mac_out_valid !== {16{output_due==tick}})
      $fatal(1,"Early, late or split MAC completion: edge=%0d due=%0d valid=%b",
             tick,output_due,dut.u_array.mac_out_valid);
    if (!rst_n) begin
      if (executing) reset_exec=reset_exec+1;
      if (pending) reset_pending=reset_pending+1;
      executing=0; pending=0; remaining=0; output_due=0; next_input=0;
      active_mode=0;
      for(q=0;q<16;q=q+1) begin sums[q]=0; held[q]=0; end
    end else begin
      if (pending && !out_ready) stalls=stalls+1;
      if ((executing || pending) && start_valid) busy_starts=busy_starts+1;
      if (!executing && !pending && start_valid && !descriptor_ok()) invalid=invalid+1;
      if (exp_ir && !in_valid) bubbles=bubbles+1;
      if (hs_out) begin pending=0; delivered=delivered+1; end
      if (output_due==tick) begin
        for(q=0;q<16;q=q+1) held[q]=sums[q];
        executing=0; pending=1; output_due=0; presented=presented+1;
      end
      if (hs_start) begin
        starts=starts+1; starts_mode[start_mode]=starts_mode[start_mode]+1;
        if (just_delivered) next_start=next_start+1;
        executing=1; remaining=int'(k_elements); active_mode=start_mode;
        next_input=tick+1;
        for(q=0;q<16;q=q+1) sums[q]=0;
      end
      if (hs_in) begin
        inputs=inputs+1;
        if(active_mode==INT4) begin
          lanes=(remaining<4)?remaining:4; width=4;
          if(lanes<4) begin
            tail_beats=tail_beats+1;
            pad_mask=16'hFFFF << (4*lanes);
            for(q=0;q<4;q=q+1)
              if ((a_rows[16*q+:16]&pad_mask) !== pad_mask ||
                  (b_cols[16*q+:16]&pad_mask) !== pad_mask)
                $fatal(1,"Missing tail poison on row/col %0d",q);
          end
        end else begin lanes=1; width=(active_mode==INT8)?8:16; end
        for(lane=0;lane<lanes;lane=lane+1)
          for(r=0;r<4;r=r+1)
            for(c=0;c<4;c=c+1) begin
              av=decode(a_rows[16*r+:16]>>(lane*width),width);
              bv=decode(b_cols[16*c+:16]>>(lane*width),width);
              sums[4*r+c]=sums[4*r+c]+av*bv;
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
    cross_check();
    if ({start_ready,in_ready,out_valid} !== {exp_sr,exp_ir,pending})
      $fatal(1,"4x4 handshake edge=%0d mode=%b left=%0d expected=%b%b%b got=%b%b%b",
             tick,active_mode,remaining,exp_sr,exp_ir,pending,start_ready,in_ready,out_valid);
    for(q=0;q<16;q=q+1) begin
      held_bits[36*q+:36]=held[q][35:0];
      if (((^c_tile[36*q+:36])===1'bx) ||
          c_tile[36*q+:36] !== held[q][35:0])
        $fatal(1,"4x4 C[%0d][%0d] edge=%0d mode=%b expected=%0d got=%0d",
               q/4,q%4,tick,active_mode,held[q],$signed(c_tile[36*q+:36]));
    end
    if (out_valid && {c_tile[180+:36],c_tile[144+:36],c_tile[36+:36],c_tile[0+:36]} !== new_tile)
      $fatal(1,"4x4 upper-left block differs from DIM=2, edge=%0d",tick);
    initialized=1;
  end

  for(genvar p=0;p<16;p=p+1) begin : g_check
    localparam integer CELL=p;
    wire child_start = dut.u_array.g_cell[CELL].u_mac.start_valid &&
                       dut.u_array.g_cell[CELL].u_mac.start_ready;
    wire child_input = dut.u_array.g_cell[CELL].u_mac.in_valid &&
                       dut.u_array.g_cell[CELL].u_mac.in_ready;
    wire [15:0] child_a=dut.u_array.g_cell[CELL].u_mac.a;
    wire [15:0] child_b=dut.u_array.g_cell[CELL].u_mac.b;
    always @(posedge clk) begin
      if (child_start !== (start_valid && start_ready) ||
          child_input !== (in_valid && in_ready))
        $fatal(1,"Split MAC handshake at cell %0d time=%0t",CELL,$time);
      if (child_input && mode_before==INT4 && remaining_before<4 &&
          (((child_a|child_b) & (16'hFFFF<<(4*remaining_before))) !== 16'b0))
        $fatal(1,"Tail data reached MAC %0d",CELL);
    end
  end
  // A falling-edge snapshot avoids races with the rising-edge scoreboard.
  int remaining_before=0;
  logic [1:0] mode_before=0;
  always @(negedge clk) begin
    remaining_before=remaining;
    mode_before=active_mode;
  end
  task automatic step(input logic rn,sv,input logic [1:0] m,input logic [6:0] k,
                      input logic iv,ordy,input logic [63:0] av_bus,bv_bus);
    begin
      @(negedge clk);
      rst_n=rn; start_valid=sv; start_mode=m; k_elements=k;
      in_valid=iv; out_ready=ordy;
      a_rows=av_bus; b_cols=bv_bus;
      @(posedge clk); #2;
    end
  endtask
  task automatic idle(input bit ready);
    step(1,0,INT8,7'd16,0,ready,64'hCAFE_BEEF_ABCD_1234,64'h1234_5678_FEDC_9876);
  endtask
  task automatic begin_job(input logic [1:0] m,input int k);
    int n,prev_in;
    begin
      n=starts; prev_in=inputs;
      step(1,1,m,7'(k),1,0,64'hCCCC_DDDD_BEEF_DEAD,64'hEEEE_FFFF_8888_9999);
      if(starts!=n+1 || inputs!=prev_in)
        $fatal(1,"Descriptor/early input error: mode=%b K=%0d",m,k);
    end
  endtask
  task automatic submit(input logic [63:0] av_bus,bv_bus);
    int n;
    begin
      n=inputs;
      while(inputs==n) step(1,1,INT4,7'd64,1,0,av_bus,bv_bus);
    end
  endtask
  task automatic wait_result;
    while(!out_valid) step(1,1,INT8,7'd1,1,0,64'hFFFF_FFFF_FFFF_FFFF,64'hFFFF_FFFF_FFFF_FFFF);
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
    logic [63:0] x,y;
    integer rc;
    begin
      begin_job(m,k);
      off=0;
      while(off<k) begin
        x='1; y='1;
        if(m==INT4) begin
          n=((k-off)<4)?k-off:4;
          for(l=0;l<n;l=l+1)
            for(rc=0;rc<4;rc=rc+1) begin
              rng=advance(rng);
              {x[16*rc+4*l+:4],y[16*rc+4*l+:4]}=rng[7:0];
            end
        end else begin
          n=1;
          for(rc=0;rc<4;rc=rc+1) begin
            rng=advance(rng); {x[16*rc+:16],y[16*rc+:16]}=rng;
          end
        end
        if(rng[0]) idle(0);
        submit(x,y);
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
    $dumpvars(1,dut);
    $dumpvars(3,dut.u_array);
    $dumpvars(1,u_dim2,u_old);
    for(i=0;i<16;i=i+1) begin sums[i]=0; held[i]=0; end
    for(i=0;i<3;i=i+1) starts_mode[i]=0;
    if ($bits(dut.clk)!=1 || $bits(dut.rst_n)!=1 ||
        $bits(dut.start_valid)!=1 || $bits(dut.start_ready)!=1 ||
        $bits(dut.start_mode)!=2 || $bits(dut.k_elements)!=7 ||
        $bits(dut.in_valid)!=1 || $bits(dut.in_ready)!=1 ||
        $bits(dut.a_rows)!=64 || $bits(dut.b_cols)!=64 ||
        $bits(dut.out_valid)!=1 || $bits(dut.out_ready)!=1 || $bits(dut.c_tile)!=576 ||
        $bits(u_dim2.a_rows)!=32 || $bits(u_dim2.b_cols)!=32 || $bits(u_dim2.c_tile)!=144)
      $fatal(1,"Array port width mismatch");

    // First cross-check all modes against the separately maintained 2x2.
    rng=SEED;
    exercise(INT4,5,1); exercise(INT8,2,0); exercise(INT16,2,1);
    if(delivered!=3 || cross_samples==0) $fatal(1,"Incomplete DIM=2 cross-check phase");
    $display("DIM=2 initial cross-check passed: tasks=%0d edge_samples=%0d",
             delivered,cross_samples);

    // A=[[1,-2],[3,4],[-1,5],[2,-3]], B=[[5,-6,7,8],[-2,3,-4,-5]].
    begin_job(INT8,2);
    submit(64'hAB02_CDFF_EF03_0101,64'hAB08_C107_D2FA_9305);
    idle(0);
    submit(64'hF1FD_E205_D304_C4FE,64'hA1FB_B2FC_C303_D4FE);
    wait_result();
    if (c_tile !== {36'sd31,36'sd26,-36'sd21,36'sd16,
                     -36'sd33,-36'sd27,36'sd21,-36'sd15,
                     36'sd4,36'sd5,-36'sd6,36'sd7,
                     36'sd18,36'sd15,-36'sd12,36'sd9})
      $fatal(1,"4x4 signed directed matrix mismatch: %h",c_tile);
    base_inputs=stalls;
    repeat(3) step(1,1,INT16,7'd1,1,0,64'hFFFF_FFFF_FFFF_FFFF,64'hFFFF_FFFF_FFFF_FFFF);
    $display("4x4 signed INT8 literal matrix passed; held for %0d rising edges",stalls-base_inputs);
    release_result();

    begin_job(INT16,16);
    repeat(16) submit({4{16'h8000}},{4{16'h8000}});
    wait_result();
    if(c_tile !== {16{36'h400000000}})
      $fatal(1,"INT16 max tile mismatch: %h",c_tile);
    $display("INT16 maximum K=16: all 16 results = %0d (0x%09h)",
             $signed(c_tile[0+:36]),c_tile[0+:36]);
    release_result();

    rng=SEED;
    exercise(INT4,1,0); exercise(INT4,3,0); exercise(INT4,4,0);
    exercise(INT4,5,0); exercise(INT4,63,0); exercise(INT4,64,0);
    exercise(INT8,1,0); exercise(INT8,16,0);
    exercise(INT16,1,0); exercise(INT16,16,0);
    $display("Directed boundaries passed: INT4 K=1/3/4/5/63/64; INT8/INT16 K=1/16");

    step(1,1,INT4,7'd0,1,1,64'd0,64'd0);
    step(1,1,INT4,7'd65,1,1,64'd0,64'd0);
    step(1,1,INT4,7'd127,1,1,64'd0,64'd0);
    step(1,1,INT8,7'd0,1,1,64'd0,64'd0);
    step(1,1,INT8,7'd17,1,1,64'd0,64'd0);
    step(1,1,INT16,7'd0,1,1,64'd0,64'd0);
    step(1,1,INT16,7'd17,1,1,64'd0,64'd0);
    step(1,1,2'b11,7'd1,1,1,64'd0,64'd0);

    begin_job(INT16,2);
    submit(64'h1122_3344_7788_8000,64'hAABB_CCDD_8000_8800);
    idle(0);
    step(0,1,INT8,7'd1,1,1,64'd0,64'd0);
    begin_job(INT8,1);
    submit(64'h0009_0008_0003_0002,64'h0006_0005_0007_0004);
    wait_result();
    idle(0);
    step(0,1,INT4,7'd1,1,0,64'd0,64'd0);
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
    $display("DIM=2 vs old 2x2: %0d pre/post-edge samples",cross_samples);
    $display("MORPHCORE_ARRAY_4X4 TEST PASSED: starts=%0d presented=%0d delivered=%0d beats=%0d invalid=%0d reset_exec=%0d reset_pending=%0d stalls=%0d busy_starts=%0d bubbles=%0d tail_beats=%0d next_start=%0d mode_starts=%0d/%0d/%0d",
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
