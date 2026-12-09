`timescale 1ns/1ps
module tb_morphcore_k_accumulator;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0, start_valid = 0, in_valid = 0, out_ready = 0;
  logic [1:0] start_mode = 0;
  logic [9:0] k_total = 1;
  logic [511:0] bias_tile = '0;
  logic [63:0] a_rows = '0, b_cols = '0;
  wire start_ready, in_ready, out_valid;
  wire [767:0] c_tile;
  morphcore_k_accumulator dut (.*);

  int cycle = 0;
  always @(posedge clk) cycle <= cycle + 1;
  initial begin
    #100000;
    $fatal(1, "Watchdog expired");
  end
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(1, tb_morphcore_k_accumulator);
  end

  function automatic longint signed operand(input int mode, lane, k,
                                              input bit rhs, extreme);
    longint signed v;
    if (extreme) return -32768;
    v = rhs ? (193*k + 61*lane + 7*k*lane + 11)
            : (137*k + 29*lane + 13*k*lane + 3);
    case (mode)
      0: return (v % 16) - 8;
      1: return (v % 256) - 128;
      default: return ((53*v) % 65536) - 32768;
    endcase
  endfunction

  function automatic longint signed bias(input int cell_idx);
    return (cell_idx % 2) ? (64'sd2147483647 - 7919*cell_idx)
                          : (-64'sd2147483648 + 4001*cell_idx);
  endfunction

  task automatic drive_beat(input int mode, k, n, input bit extreme);
    a_rows = '1;
    b_cols = '1;
    for (int i=0; i<4; i++) begin
      case (mode)
        0: for (int j=0; j<4; j++) begin
          // Nonzero padding in both operands must not contribute.
          a_rows[16*i+4*j+:4] = k+j<n ? 4'(operand(mode,i,k+j,0,extreme)) : 4'h7;
          b_cols[16*i+4*j+:4] = k+j<n ? 4'(operand(mode,i,k+j,1,extreme)) : 4'h8;
        end
        1: begin
          a_rows[16*i+:8] = 8'(operand(mode,i,k,0,extreme));
          b_cols[16*i+:8] = 8'(operand(mode,i,k,1,extreme));
        end
        2: begin
          a_rows[16*i+:16] = 16'(operand(mode,i,k,0,extreme));
          b_cols[16*i+:16] = 16'(operand(mode,i,k,1,extreme));
        end
      endcase
    end
  endtask

  task automatic reset_dut;
    rst_n = 0;
    out_ready = 1;
    #1;
    if ({start_ready,in_ready,out_valid} !== 3'b000)
      $fatal(1,"Reset did not immediately gate handshakes");
    @(negedge clk);
    start_valid = 0;
    in_valid = 0;
    out_ready = 0;
    rst_n = 1;
    #1;
    if ({in_ready,out_valid} !== 2'b00) $fatal(1,"Reset did not abort task");
    @(negedge clk);
  endtask

  task automatic reject(input int mode, n);
    start_mode = 2'(mode);
    k_total = 10'(n);
    start_valid = 1;
    in_valid = 1;
    repeat (2) begin
      @(posedge clk);
      if ({start_ready,in_ready,out_valid} !== 3'b000)
        $fatal(1,"Accepted illegal descriptor mode=%0d K=%0d",mode,n);
    end
    @(negedge clk);
    start_valid = 0;
    in_valid = 0;
  endtask

  // abort_kind: 0 = normal retire, 1 = reset after first beat,
  // 2 = reset while output is pending.
  task automatic run_case(input int mode, n, input bit extreme, bubbles,
                          input int abort_kind);
    longint signed expected [0:15];
    longint signed dot, actual;
    logic [767:0] held;
    int step_k, start_cycle, blocks, blocked_beats;
    step_k = mode == 0 ? 4 : 1;
    blocks = mode == 0 ? (n+63)/64 : (n+15)/16;
    blocked_beats = 0;
    for (int p=0; p<16; p++) begin
      dot = 0;
      for (int k=0; k<n; k++)
        dot += operand(mode,p/4,k,0,extreme)*operand(mode,p%4,k,1,extreme);
      if (extreme && n==17 && dot != 64'sd18253611008)
        $fatal(1,"Independent extreme-case expectation is wrong");
      expected[p] = dot + bias(p);
      bias_tile[32*p+:32] = 32'(bias(p));
    end
    start_mode = 2'(mode);
    k_total = 10'(n);
    start_valid = 1;
    in_valid = 1;
    out_ready = 0;
    drive_beat(mode,0,n,extreme);
    @(posedge clk);
    if ({start_ready,in_ready,out_valid} !== 3'b100)
      $fatal(1,"Descriptor/data same-cycle handshake mismatch");
    start_cycle = cycle + 1;
    @(negedge clk);
    // Keep offering a legal competing descriptor; nothing may accept it.
    start_mode = 2'((mode+1)%3);
    k_total = 3;
    bias_tile = '1;

    for (int k=0; k<n; k+=step_k) begin
      if (bubbles && k!=0 && (k/step_k)%5==2) begin
        in_valid = 0;
        a_rows = 'x;
        b_cols = 'x;
        @(posedge clk);
        if ({start_ready,out_valid} !== 2'b00) $fatal(1,"Unexpected handshake in bubble");
        @(negedge clk);
      end
      drive_beat(mode,k,n,extreme);
      in_valid = 1;
      @(posedge clk);
      while (in_ready !== 1'b1) begin
        if ({start_ready,in_ready,out_valid} !== 3'b000)
          $fatal(1,"Unexpected handshake while input stalled");
        blocked_beats++;
        @(posedge clk);
      end
      if ({start_ready,out_valid} !== 2'b00) $fatal(1,"Unexpected handshake during data");
      @(negedge clk);
      if (abort_kind==1) begin
        $display("Active abort mode=%0d K=%0d: reset before out_valid",mode,n);
        reset_dut();
        disable run_case;
      end
    end
    if (blocked_beats < blocks) $fatal(1,"Missing block-boundary input stalls");
    // An extra offered beat must not be accepted while producing the result.
    while (out_valid !== 1'b1) begin
      @(posedge clk);
      if ({start_ready,in_ready,out_valid} !== 3'b000)
        $fatal(1,"Unexpected handshake after final beat");
      @(negedge clk);
    end
    $display("INT%0d K=%0d start-to-out_valid=%0d cycles",
             4 << mode,n,cycle-start_cycle);
    for (int p=0; p<16; p++) begin
      actual = $signed(c_tile[48*p+:48]);
      if ($isunknown(actual) || actual !== expected[p])
        $fatal(1,"mode=%0d K=%0d C[%0d] got %0d expected %0d",mode,n,p,actual,expected[p]);
    end
    held = c_tile;
    repeat (5) begin
      @(posedge clk);
      if ({start_ready,in_ready,out_valid} !== 3'b001 || c_tile !== held)
        $fatal(1,"Output/ready changed under backpressure");
      @(negedge clk);
    end
    if (abort_kind==2) begin
      $display("Pending output reset mode=%0d K=%0d",mode,n);
      reset_dut();
    end else begin
      out_ready = 1;
      @(posedge clk);
      if ({start_ready,in_ready,out_valid} !== 3'b001 || c_tile !== held)
        $fatal(1,"Bad retirement handshake");
      @(negedge clk);
      start_valid = 0;
      in_valid = 0;
      out_ready = 0;
      @(posedge clk);
      if ({start_ready,in_ready,out_valid} !== 3'b100)
        $fatal(1,"Did not return to idle after retirement");
      @(negedge clk);
    end
  endtask

  initial begin
    @(negedge clk);
    reset_dut();
    reject(3,1);
    reject(0,0);
    reject(1,785);
    reject(2,1023);
    run_case(2,17,1,0,0);
    run_case(2,784,0,1,0);
    run_case(1,17,0,1,0);
    run_case(0,65,0,0,0);
    run_case(2,17,0,0,1);
    run_case(0,1,0,0,2);
    run_case(1,1,0,0,0);
    $display("MORPHCORE_K_ACCUMULATOR_TEST_PASSED");
    $finish;
  end
endmodule
