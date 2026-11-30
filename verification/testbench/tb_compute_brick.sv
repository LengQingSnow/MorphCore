`timescale 1ns/1ps
module tb_compute_brick;
  reg [3:0] a, b;
  reg a_signed, b_signed;
  wire signed [8:0] product;

  compute_brick dut (
    .a(a), .b(b), .a_signed(a_signed), .b_signed(b_signed),
    .product(product)
  );

  // Test matrix: UU, US, SU and SS; all 16x16 bit pairs in each mode.
  // Includes zero, sign-boundary encodings, 225 and both mixed -120 cases.
  // No clock, reset, queue or valid: check every vector after settling.
  integer mode, ai, bi;
  integer a_value, b_value, expected;
  integer mode_checks;
  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_compute_brick);
    if ($bits(dut.a) != 4 || $bits(dut.b) != 4 ||
        $bits(dut.a_signed) != 1 || $bits(dut.b_signed) != 1 ||
        $bits(dut.product) != 9)
      $fatal(1, "Compute Brick port width mismatch");
    for (mode = 0; mode < 4; mode = mode + 1) begin
      {a_signed, b_signed} = mode[1:0];
      mode_checks = 0;
      for (ai = 0; ai < 16; ai = ai + 1)
        for (bi = 0; bi < 16; bi = bi + 1) begin
          a = ai[3:0];
          b = bi[3:0];
          // Decode 4-bit two's complement, then multiply as integers.
          a_value = (a_signed && ai >= 8) ? ai - 16 : ai;
          b_value = (b_signed && bi >= 8) ? bi - 16 : bi;
          expected = a_value * b_value;
          #1;
          if ((^product) === 1'bx)
            $fatal(1, "X/Z product: mode=%02b a=%h b=%h", mode[1:0], a, b);
          if ($signed(product) !== expected)
            $fatal(1, "mode=%02b a=%h b=%h expected=%0d got=%0d",
                   mode[1:0], a, b, expected, $signed(product));
          if ((dut.product < 9'sd0) !== (expected < 0))
            $fatal(1, "Output port must represent a signed product");
          mode_checks = mode_checks + 1;
        end
      if (mode_checks != 256)
        $fatal(1, "Missing vectors for mode %02b", mode[1:0]);
      $display("mode=%02b checked=%0d", mode[1:0], mode_checks);
    end
    $display("COMPUTE_BRICK TEST PASSED");
    $finish;
  end

  initial begin
    #2048;
    $fatal(1, "Compute Brick testbench timeout");
  end
endmodule
