`timescale 1ns/1ps
module tb_int4_dot_product;
  reg [15:0] a, b;
  wire signed [15:0] result;
  int passed = 0;
  int lane, ai, bi, i, lane_start;
  reg [15:0] lane_a, lane_b;
  localparam logic [31:0] RANDOM_SEED = 32'h4D4F5250;
  localparam int RANDOM_COUNT = 1024;
  reg [31:0] rng;

  int4_dot_product dut (.a(a), .b(b), .result(result));

  function automatic int decode_int4(input logic [3:0] raw);
    int unsigned magnitude;
    begin
      magnitude = {28'b0, raw};
      decode_int4 = (magnitude >= 8) ? int'(magnitude) - 16 : int'(magnitude);
    end
  endfunction

  // Decode and multiply in integers, independent of the Brick and adder tree.
  function automatic int reference_dot(input logic [15:0] av, bv);
    int k, acc;
    logic [15:0] a_shift, b_shift;
    begin
      acc = 0;
      a_shift = av;
      b_shift = bv;
      for (k = 0; k < 4; k = k + 1) begin
        acc = acc + decode_int4(a_shift[3:0]) * decode_int4(b_shift[3:0]);
        a_shift = a_shift >> 4;
        b_shift = b_shift >> 4;
      end
      reference_dot = acc;
    end
  endfunction

  // Fixed xorshift32 sequence; both halves supply packed four-lane inputs.
  function automatic logic [31:0] next_random(input logic [31:0] state);
    logic [31:0] x;
    begin
      x = state ^ (state << 13);
      x = x ^ (x >> 17);
      next_random = x ^ (x << 5);
    end
  endfunction

  task automatic check_vector(input logic [15:0] av, bv);
    int expected;
    logic [15:0] expected_bits;
    begin
      a = av;
      b = bv;
      expected = reference_dot(av, bv);
      expected_bits = expected[15:0];
      #1;
      if ((^result) === 1'bx)
        $fatal(1, "vector=%0d a=%04h b=%04h result contains X/Z: %h",
               passed + 1, av, bv, result);
      if (result !== expected_bits || (dut.result < 16'sd0) !== (expected < 0))
        $fatal(1, "vector=%0d a=%04h b=%04h expected=%0d (0x%04h) got=%0d (0x%04h)",
               passed + 1, av, bv, expected, expected_bits, result, result);
      passed = passed + 1;
    end
  endtask

  task automatic check_directed(input logic [15:0] av, bv, literal_bits);
    begin
      check_vector(av, bv);
      if (result !== literal_bits)
        $fatal(1, "directed a=%04h b=%04h literal=%04h got=%04h",
               av, bv, literal_bits, result);
      $display("directed a=0x%04h b=0x%04h result=%0d bits=0x%04h",
               av, bv, result, result);
    end
  endtask

  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_int4_dot_product);
    if ($bits(dut.a) != 16 || $bits(dut.b) != 16 || $bits(dut.result) != 16)
      $fatal(1, "INT4 port width mismatch");

    check_directed(16'h8888, 16'h8888, 16'h0100);
    check_directed(16'h8888, 16'h7777, 16'hFF20);
    check_directed(16'h73F8, 16'hD287, 16'hFFC1);

    for (lane = 0; lane < 4; lane = lane + 1) begin
      lane_start = passed;
      for (ai = 0; ai < 16; ai = ai + 1)
        for (bi = 0; bi < 16; bi = bi + 1) begin
          lane_a = 16'b0;
          lane_b = 16'b0;
          lane_a[4*lane +: 4] = ai[3:0];
          lane_b[4*lane +: 4] = bi[3:0];
          check_vector(lane_a, lane_b);
        end
      if (passed - lane_start != 256)
        $fatal(1, "Bad exhaustive count for lane %0d", lane);
      $display("isolated lane=%0d passed=%0d", lane, passed - lane_start);
    end

    rng = RANDOM_SEED;
    lane_start = passed;
    for (i = 0; i < RANDOM_COUNT; i = i + 1) begin
      rng = next_random(rng);
      check_vector(rng[31:16], rng[15:0]);
    end
    $display("random seed=0x%08h passed=%0d", RANDOM_SEED, passed - lane_start);

    if (passed != 3 + 4*256 + RANDOM_COUNT)
      $fatal(1, "Incomplete test: %0d vectors passed", passed);
    $display("INT4_DOT_PRODUCT TEST PASSED: %0d vectors", passed);
    $finish;
  end

  initial begin
    #4096;
    $fatal(1, "INT4 dot product testbench timeout");
  end
endmodule
