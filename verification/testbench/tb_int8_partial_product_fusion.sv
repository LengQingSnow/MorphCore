`timescale 1ns/1ps
module tb_int8_partial_product_fusion;
  logic [7:0] a, b;
  wire signed [15:0] result;
  int ai, bi;
  int passed = 0;
  localparam int EXHAUSTIVE_COUNT = 256 * 256;

  int8_partial_product_fusion dut (.a(a), .b(b), .result(result));

  // Whole-byte two's-complement decoding, independent of the DUT split.
  function automatic int decode_int8(input logic [7:0] raw);
    int value;
    begin
      value = int'({1'b0, raw});
      decode_int8 = (value >= 128) ? value - 256 : value;
    end
  endfunction

  task automatic check_vector(input logic [7:0] av, bv);
    int expected;
    logic [15:0] expected_bits;
    begin
      a = av;
      b = bv;
      expected = decode_int8(av) * decode_int8(bv);
      expected_bits = expected[15:0];
      #1;
      if ((^result) === 1'bx)
        $fatal(1, "X/Z: a=%02h b=%02h expected=%0d (0x%04h) got=%04h",
               av, bv, expected, expected_bits, result);
      if (result !== expected_bits ||
          (dut.result < 16'sd0) !== (expected < 0))
        $fatal(1, "a=%02h b=%02h expected=%0d (0x%04h) got=%0d (0x%04h)",
               av, bv, expected, expected_bits, dut.result, result);
      passed = passed + 1;
    end
  endtask

  task automatic check_directed(input logic [7:0] av, bv,
                                input logic [15:0] expected_literal);
    begin
      check_vector(av, bv);
      if (result !== expected_literal)
        $fatal(1, "directed a=%02h b=%02h expected=%04h got=%04h",
               av, bv, expected_literal, result);
      $display("directed a=0x%02h b=0x%02h result=%0d bits=0x%04h",
               av, bv, result, result);
    end
  endtask

  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, a, b, result);
    if ($bits(dut.a) != 8 || $bits(dut.b) != 8 || $bits(dut.result) != 16)
      $fatal(1, "INT8 port width mismatch: expected a=8 b=8 result=16");

    check_directed(8'hE5, 8'h1D, 16'hFCF1);
    check_directed(8'h0F, 8'h0F, 16'h00E1);
    check_directed(8'h80, 8'h80, 16'h4000);
    check_directed(8'h80, 8'h7F, 16'hC080);

    for (ai = 0; ai < 256; ai = ai + 1)
      for (bi = 0; bi < 256; bi = bi + 1)
        check_vector(ai[7:0], bi[7:0]);

    if (passed != 4 + EXHAUSTIVE_COUNT)
      $fatal(1, "Incomplete INT8 test: expected %0d vectors, got %0d",
             4 + EXHAUSTIVE_COUNT, passed);
    $display("INT8_FUSION TEST PASSED: %0d vectors (4 directed + %0d exhaustive)",
             passed, passed - 4);
    $finish;
  end

  initial begin
    #66000;
    $fatal(1, "INT8 testbench timeout: %0d vectors passed", passed);
  end
endmodule
