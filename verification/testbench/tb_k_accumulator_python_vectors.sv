`timescale 1ns/1ps
module tb_k_accumulator_python_vectors;
  logic clk = 0;
  always #5 clk = ~clk;

  logic rst_n = 0, start_valid = 0, in_valid = 0, out_ready = 0;
  logic [1:0] start_mode = 0;
  logic [9:0] k_total = 0;
  logic [511:0] bias_tile = 0;
  logic [63:0] a_rows = 0, b_cols = 0;
  wire start_ready, in_ready, out_valid;
  wire [767:0] c_tile;
  morphcore_k_accumulator dut (.*);

  integer cycle = 0;
  always @(posedge clk)
    cycle <= cycle + 1;

  integer stream, cases, mode, total_k, beats, accepted_cycle;
  logic [767:0] held_tile;
  logic [511:0] descriptor_bias;
  logic [63:0] beat_a, beat_b;

  initial begin
    stream = $fopen("stimulus.txt", "r");
    if (!stream || $fscanf(stream, "%d", cases) != 1)
      $fatal(1, "Cannot read stimulus.txt");
    repeat (3) @(negedge clk);
    rst_n = 1;
    for (integer test_id = 0; test_id < cases; test_id = test_id + 1) begin
      if ($fscanf(stream, "%d %d %d %h", mode, total_k, beats, descriptor_bias) != 4)
        $fatal(1, "Invalid descriptor at %0d", test_id);
      start_mode = mode[1:0];
      k_total = total_k[9:0];
      bias_tile = descriptor_bias;
      start_valid = 1;
      @(posedge clk);
      while (start_ready !== 1'b1) @(posedge clk);
      accepted_cycle = cycle + 1;
      @(negedge clk);
      start_valid = 0;
      start_mode = 2'b11;
      k_total = 0;
      bias_tile = 0;
      for (integer beat = 0; beat < beats; beat = beat + 1) begin
        if ($fscanf(stream, "%h %h", beat_a, beat_b) != 2)
          $fatal(1, "Invalid input beat at test %0d beat %0d", test_id, beat);
        if (beat % 11 == 0) @(negedge clk);
        a_rows = beat_a;
        b_cols = beat_b;
        in_valid = 1;
        @(posedge clk);
        while (in_ready !== 1'b1) @(posedge clk);
        @(negedge clk);
        in_valid = 0;
      end
      while (out_valid !== 1'b1) @(negedge clk);
      held_tile = c_tile;
      $display("RESULT %0d %0d %0192h", test_id, cycle - accepted_cycle, held_tile);
      repeat (5) begin
        @(negedge clk);
        if (out_valid !== 1'b1 || c_tile !== held_tile)
          $fatal(1, "Output changed under backpressure");
      end
      out_ready = 1;
      @(negedge clk);
      out_ready = 0;
    end
    $fclose(stream);
    $finish;
  end

  initial begin
    #2000000;
    $fatal(1, "Timeout");
  end
endmodule
