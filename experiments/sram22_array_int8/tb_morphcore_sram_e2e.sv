module tb_morphcore_sram_e2e;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0, mem_wr_valid = 0, start_valid = 0, out_ready = 0;
  logic [7:0] mem_wr_addr = 0;
  logic [31:0] mem_wr_data = 0;
  wire [3:0] mem_wr_mask = 4'hf;
  wire mem_wr_ready, start_ready, out_valid;
  wire [767:0] c_tile;
  wire start_bank = 1'b0;
  morphcore_sram_int8_k2 dut (.*);

  logic [31:0] words [0:3];
  logic [767:0] held_tile;
  logic signed [47:0] expected;
  int accepted = 0;

  always @(posedge clk)
    if (out_valid && out_ready) accepted <= accepted + 1;

  initial begin
    words[0] = 32'hfc03fe01;
    words[1] = 32'h08f90605;
    words[2] = 32'h04ff02fd;
    words[3] = 32'hfb0107fe;
    repeat (2) @(negedge clk);
    if ({mem_wr_ready,start_ready,out_valid} !== 3'b000)
      $fatal(1, "Reset handshake gating");
    rst_n = 1;
    for (int i=0; i<4; i++) begin
      mem_wr_valid = 1;
      mem_wr_addr = 8'(i);
      mem_wr_data = words[i];
      start_valid = (i == 3);
      @(posedge clk);
      if ({mem_wr_ready,start_ready,out_valid} !== 3'b100)
        $fatal(1, "Write handshake/priority at address %0d", i);
      @(negedge clk);
    end
    mem_wr_valid = 0;
    @(posedge clk);
    if (start_ready !== 1'b1) $fatal(1, "Start not accepted");
    @(negedge clk);
    start_valid = 0;
    // Offer a conflicting write during the whole computation and reply stall.
    mem_wr_valid = 1;
    mem_wr_addr = 0;
    mem_wr_data = 0;
    do begin
      @(posedge clk);
      if ({mem_wr_ready,start_ready} !== 2'b00)
        $fatal(1, "Host ready before tile acceptance");
    end while (out_valid !== 1'b1);

    held_tile = c_tile;
    for (int r=0; r<4; r++)
      for (int c=0; c<4; c++) begin
        expected = 0;
        for (int k=0; k<2; k++)
          expected = expected + int'($signed(words[2*k][8*r+:8])) *
                                int'($signed(words[2*k+1][8*c+:8]));
        if ($isunknown(expected) || c_tile[48*(4*r+c)+:48] !== expected)
          $fatal(1, "C[%0d,%0d] got %h expected %h",
                 r, c, c_tile[48*(4*r+c)+:48], expected);
      end
    repeat (3) begin
      @(posedge clk);
      if ({out_valid,mem_wr_ready,start_ready} !== 3'b100 || c_tile !== held_tile)
        $fatal(1, "Tile or handshake changed under backpressure");
    end
    @(negedge clk);
    out_ready = 1;
    @(posedge clk);
    if ({out_valid,mem_wr_ready,start_ready} !== 3'b100 || c_tile !== held_tile)
      $fatal(1, "Tile not held through acceptance");
    @(negedge clk);
    if (mem_wr_ready !== 1'b1) $fatal(1, "Writes did not reopen");
    mem_wr_valid = 0;
    repeat (3) begin
      @(posedge clk);
      if (out_valid !== 1'b0 || accepted != 1)
        $fatal(1, "Expected exactly one accepted tile");
    end
    $display("MORPHCORE_SRAM_TILE=%0192h", held_tile);
    $display("MORPHCORE_SRAM_E2E_PASSED");
    $finish;
  end
  initial begin
    repeat (120) @(posedge clk);
    $fatal(1, "E2E timeout");
  end
endmodule
