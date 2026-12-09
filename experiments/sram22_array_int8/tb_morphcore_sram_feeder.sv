module tb_morphcore_sram_feeder;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0, start = 0, in_ready = 0;
  wire req_valid, in_valid;
  wire [7:0] req_addr;
  wire [63:0] a_rows, b_cols;
  logic rsp_valid = 0;
  logic [31:0] rsp_data = 0;
  morphcore_sram_feeder dut (.*);

  logic [1:0] pending = 0;
  logic [31:0] data_q = 0;
  logic [31:0] words [0:3];
  logic [127:0] pairs [0:1];
  int requests = 0, accepted = 0;

  // Deterministic registered response: valid/data appear after edge N+2.
  always @(posedge clk) begin
    if (!rst_n) begin
      pending <= 0;
      rsp_valid <= 0;
      requests <= 0;
      accepted <= 0;
    end else begin
      {rsp_valid,pending} <= {pending,req_valid};
      if (pending[1]) rsp_data <= data_q;
      if (req_valid) begin
        if (pending != 0 || rsp_valid || requests >= 4 ||
            req_addr !== 8'(requests) || (requests >= 2 && accepted != 1))
          $fatal(1, "Unexpected or overlapping read %h (#%0d)", req_addr, requests);
        data_q <= words[requests];
        requests <= requests + 1;
      end
      if (in_valid) begin
        if (accepted >= 2 || requests != 2*(accepted+1) ||
            {a_rows,b_cols} !== pairs[accepted])
          $fatal(1, "Wrong or premature pair #%0d", accepted);
        if (in_ready) accepted <= accepted + 1;
      end
    end
  end

  initial begin
    words[0] = 32'hfc03fe01;
    words[1] = 32'h08f90605;
    words[2] = 32'h04ff02fd;
    words[3] = 32'hfb0107fe;
    pairs[0] = 128'hfffc_0003_fffe_0001_0008_fff9_0006_0005;
    pairs[1] = 128'h0004_ffff_0002_fffd_fffb_0001_0007_fffe;
    repeat (2) @(negedge clk);
    rst_n = 1;
    start = 1;
    @(negedge clk);
    start = 0;
    // Interrupt the first read in flight; restart must begin again at address 0.
    @(negedge clk);
    if (requests != 1) $fatal(1, "Reset did not target an outstanding read");
    rst_n = 0;
    @(posedge clk);
    if ({req_valid,in_valid} !== 2'b00) $fatal(1, "Reset gating");
    @(negedge clk);
    rst_n = 1;
    repeat (4) begin
      @(posedge clk);
      if ({req_valid,in_valid} !== 2'b00) $fatal(1, "Outstanding state survived reset");
    end
    @(negedge clk);
    start = 1;
    @(negedge clk);
    start = 0;
    wait (in_valid === 1'b1);
    repeat (3) begin
      @(posedge clk);
      if (in_valid !== 1'b1 || {a_rows,b_cols} !== pairs[0] || accepted != 0)
        $fatal(1, "First pair not held while stalled");
    end
    @(negedge clk);
    in_ready = 1;
    wait (accepted == 2);
    repeat (5) begin
      @(posedge clk);
      if ({req_valid,in_valid} !== 2'b00 || requests != 4 || accepted != 2)
        $fatal(1, "Extra activity after two pairs");
    end
    $display("MORPHCORE_SRAM_FEEDER_PASSED");
    $finish;
  end
  initial begin
    repeat (100) @(posedge clk);
    $fatal(1, "Feeder timeout");
  end
endmodule
