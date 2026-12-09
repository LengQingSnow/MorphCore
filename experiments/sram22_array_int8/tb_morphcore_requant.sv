module tb_morphcore_requant;
  reg clk = 0;
  always #5 clk = ~clk;
  reg rst_n = 0;
  reg in_valid = 0;
  wire in_ready;
  reg [47:0] in_acc;
  reg [31:0] in_bias;
  reg in_relu;
  reg [15:0] in_multiplier;
  reg [5:0] in_shift;
  reg [1:0] in_precision;
  wire out_valid;
  reg out_ready = 0;
  wire [48:0] out_score;
  wire [15:0] out_data;
  morphcore_requant dut (.*);

  integer vectors, fields, count = 0;
  reg [48:0] exp_score;
  reg [15:0] exp_data;
  string filename;
  initial begin
    if (!$value$plusargs("vectors=%s", filename))
      $fatal(1, "Need +vectors=FILE");
    vectors = $fopen(filename, "r");
    if (!vectors) $fatal(1, "Cannot open vectors");
    repeat (3) @(negedge clk);
    rst_n = 1;
    while (!$feof(vectors)) begin
      fields = $fscanf(vectors, "%h %h %h %h %h %h %h %h\n",
                       in_acc, in_bias, in_relu, in_multiplier, in_shift,
                       in_precision, exp_score, exp_data);
      if (fields != 8) $fatal(1, "Malformed vector %0d", count);
      while (!in_ready) @(negedge clk);
      in_valid = 1;
      @(negedge clk);
      in_valid = 0;
      // A ready/valid receiver owns the data as soon as it accepts the input.
      in_acc = 0; in_bias = 0; in_multiplier = 0; in_shift = 0;
      while (!out_valid) @(negedge clk);
      repeat (count % 4 + 1) begin
        if (!out_valid || out_score !== exp_score || out_data !== exp_data)
          $fatal(1, "Vector %0d: got score=%h data=%h, expected score=%h data=%h",
                 count, out_score, out_data, exp_score, exp_data);
        @(negedge clk);
      end
      out_ready = 1;
      @(negedge clk);
      out_ready = 0;
      count = count + 1;
    end
    $fclose(vectors);
    if (count < 100) $fatal(1, "Too few vectors: %0d", count);
    $display("MORPHCORE_REQUANT_PASSED %0d", count);
    $finish;
  end
  initial begin
    #2000000 $fatal(1, "Requantization timeout");
  end
endmodule
