`timescale 1ns/1ps
module tb_reconfigurable_pe;
  localparam logic [1:0] INT4 = 2'b00, INT8 = 2'b01;
  localparam logic [31:0] RNG_SEED = 32'h4D4F5250;
  localparam int RANDOM_COUNT = 1024;
  logic [15:0] a, b;
  logic [1:0] mode;
  wire signed [31:0] result;
  int passed [0:3];
  int lane, ai, bi, i, lane_start, exhaustive_start, random_start;
  logic [15:0] lane_a, lane_b;
  logic [31:0] rng;

  reconfigurable_pe dut (.a(a), .b(b), .mode(mode), .result(result));

  function automatic int decode4(input logic [3:0] raw);
    int value;
    begin
      value = int'({1'b0, raw});
      decode4 = (value >= 8) ? value - 16 : value;
    end
  endfunction

  function automatic int decode8(input logic [7:0] raw);
    int value;
    begin
      value = int'({1'b0, raw});
      decode8 = (value >= 128) ? value - 256 : value;
    end
  endfunction

  // INT4 is a dot product of four decoded lanes; INT8 is one whole-byte
  // multiplication. The reference does not construct Brick partial products.
  function automatic int reference_pe(input logic [1:0] m,
                                      input logic [15:0] av, bv);
    int k, acc;
    logic [15:0] ashift, bshift;
    begin
      case (m)
        INT4: begin
          acc = 0;
          ashift = av;
          bshift = bv;
          for (k = 0; k < 4; k = k + 1) begin
            acc = acc + decode4(ashift[3:0]) * decode4(bshift[3:0]);
            ashift = ashift >> 4;
            bshift = bshift >> 4;
          end
          reference_pe = acc;
        end
        INT8: reference_pe = decode8(av[7:0]) * decode8(bv[7:0]);
        default: reference_pe = 0;
      endcase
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

  task automatic check_vector(input logic [1:0] m,
                              input logic [15:0] av, bv);
    int expected;
    begin
      mode = m;
      a = av;
      b = bv;
      expected = reference_pe(m, av, bv);
      #1;
      if ((^result) === 1'bx)
        $fatal(1, "X/Z: mode=%02b a=%04h b=%04h expected=%0d (%08h) got=%08h",
               m, av, bv, expected, expected, result);
      if (result !== expected ||
          (dut.result < 32'sd0) !== (expected < 0))
        $fatal(1, "mode=%02b a=%04h b=%04h expected=%0d (%08h) got=%0d (%08h)",
               m, av, bv, expected, expected, dut.result, result);
      passed[m] = passed[m] + 1;
    end
  endtask

  task automatic check_directed(input logic [1:0] m,
                                input logic [15:0] av, bv,
                                input logic [31:0] literal_bits);
    begin
      check_vector(m, av, bv);
      if (result !== literal_bits)
        $fatal(1, "directed mode=%02b a=%04h b=%04h expected=%08h got=%08h",
               m, av, bv, literal_bits, result);
      $display("directed mode=%02b a=%04h b=%04h result=%0d bits=%08h",
               m, av, bv, result, result);
    end
  endtask

  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, a, b, mode, result);
    for (i = 0; i < 4; i = i + 1)
      passed[i] = 0;
    if ($bits(dut.a) != 16 || $bits(dut.b) != 16 ||
        $bits(dut.mode) != 2 || $bits(dut.result) != 32)
      $fatal(1, "PE port width mismatch: expected a=16 b=16 mode=2 result=32");

    // Hold both operands constant across each mode transition.
    check_directed(INT4, 16'h00E5, 16'h001D, 32'hFFFFFFEF);
    check_directed(INT8, 16'h00E5, 16'h001D, 32'hFFFFFCF1);
    check_directed(INT4, 16'h32E5, 16'h451D, 32'h00000005);
    check_directed(INT8, 16'h32E5, 16'h451D, 32'hFFFFFCF1);
    check_directed(INT4, 16'h8888, 16'h8888, 32'h00000100);
    check_directed(INT4, 16'h8888, 16'h7777, 32'hFFFFFF20);
    check_directed(INT8, 16'h0080, 16'h0080, 32'h00004000);
    check_directed(INT8, 16'h0080, 16'h007F, 32'hFFFFC080);

    // Pair every 4-bit code with every other code on each isolated lane.
    for (lane = 0; lane < 4; lane = lane + 1) begin
      lane_start = passed[INT4];
      for (ai = 0; ai < 16; ai = ai + 1)
        for (bi = 0; bi < 16; bi = bi + 1) begin
          lane_a = 16'b0;
          lane_b = 16'b0;
          lane_a[4*lane +: 4] = ai[3:0];
          lane_b[4*lane +: 4] = bi[3:0];
          check_vector(INT4, lane_a, lane_b);
        end
      if (passed[INT4] - lane_start != 256)
        $fatal(1, "Incomplete INT4 lane %0d sweep", lane);
      $display("INT4 isolated lane=%0d passed=%0d", lane, passed[INT4] - lane_start);
    end

    rng = RNG_SEED;
    random_start = passed[INT4];
    for (i = 0; i < RANDOM_COUNT; i = i + 1) begin
      rng = next_random(rng);
      check_vector(INT4, rng[31:16], rng[15:0]);
    end
    $display("INT4 random seed=%08h passed=%0d", RNG_SEED,
             passed[INT4] - random_start);

    // Both high bytes are nonzero on every INT8 sweep vector and vary
    // with the low bytes. The independent reference ignores them.
    exhaustive_start = passed[INT8];
    for (ai = 0; ai < 256; ai = ai + 1)
      for (bi = 0; bi < 256; bi = bi + 1)
        check_vector(INT8, {1'b1, bi[6:0], ai[7:0]},
                           {1'b1, ai[6:0], bi[7:0]});
    $display("INT8 low-byte exhaustive, both high bytes nonzero: passed=%0d",
             passed[INT8] - exhaustive_start);

    check_directed(2'b10, 16'h32E5, 16'h451D, 32'h00000000);
    check_directed(2'b11, 16'h32E5, 16'h451D, 32'h00000000);
    check_vector(2'b10, 16'h8888, 16'h8888);
    check_vector(2'b11, 16'hFFFF, 16'hFFFF);
    check_vector(2'b10, 16'h0000, 16'h0000);
    check_vector(2'b11, 16'h0000, 16'h0000);

    if (passed[INT4] != 4 + 4*256 + RANDOM_COUNT ||
        passed[INT8] != 4 + 256*256 ||
        passed[2'b10] != 3 || passed[2'b11] != 3)
      $fatal(1, "Incomplete PE test: mode00=%0d mode01=%0d mode10=%0d mode11=%0d",
             passed[0], passed[1], passed[2], passed[3]);
    $display("RECONFIGURABLE_PE TEST PASSED: total=%0d mode00=%0d mode01=%0d mode10=%0d mode11=%0d",
             passed[0] + passed[1] + passed[2] + passed[3],
             passed[0], passed[1], passed[2], passed[3]);
    $finish;
  end

  initial begin
    #70000;
    $fatal(1, "PE testbench timeout: mode=%02b a=%04h b=%04h", mode, a, b);
  end
endmodule
