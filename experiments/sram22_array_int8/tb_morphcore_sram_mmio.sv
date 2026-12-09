module tb_morphcore_sram_mmio;
  logic clk = 0;
  always #5 clk = ~clk;
  logic rst_n = 0;
  logic req_valid = 0, req_write = 0, rsp_ready = 0;
  logic [31:0] req_addr = 0, req_wdata = 0;
  logic [3:0] req_wstrb = 0;
  wire req_ready, rsp_valid, rsp_error;
  wire [31:0] rsp_rdata;
  morphcore_sram_mmio dut (.*);

  localparam logic [31:0] CONTROL = 32'h10, STATUS = 32'h14, RESULTS = 32'h40;
  localparam logic [31:0] A0 = 32'hfc03fe01, B0 = 32'h08f90605;
  localparam logic [31:0] A1 = 32'h04ff02fd, B1 = 32'hfb0107fe;
  logic [31:0] value;

  task automatic access(
    input logic write_en, input logic [31:0] addr, data,
    input logic [3:0] strobe, input logic want_error,
    input int stall_cycles, output logic [31:0] read_data
  );
    logic [31:0] held;
    @(negedge clk);
    req_write = write_en;
    req_addr = addr;
    req_wdata = data;
    req_wstrb = strobe;
    req_valid = 1;
    do @(posedge clk); while (req_ready !== 1'b1);
    @(negedge clk);
    req_valid = 0;
    while (rsp_valid !== 1'b1) @(negedge clk);
    held = rsp_rdata;
    if (rsp_error !== want_error)
      $fatal(1, "addr=%h write=%b expected error=%b got %b", addr, write_en, want_error, rsp_error);
    repeat (stall_cycles) begin
      @(negedge clk);
      if (req_ready !== 1'b0 || rsp_valid !== 1'b1 ||
          rsp_rdata !== held || rsp_error !== want_error)
        $fatal(1, "Response changed under backpressure at %h", addr);
    end
    read_data = held;
    rsp_ready = 1;
    @(posedge clk);
    @(negedge clk);
    rsp_ready = 0;
    if (rsp_valid !== 1'b0) $fatal(1, "Response was delivered more than once");
  endtask

  task automatic write_word(input logic [31:0] addr, data,
                            input logic [3:0] strobe, input logic error);
    logic [31:0] discarded;
    access(1, addr, data, strobe, error, 0, discarded);
  endtask

  task automatic expect_status(input logic [31:0] expected);
    logic [31:0] status_word;
    access(0, STATUS, 0, 0, 0, 0, status_word);
    if (status_word !== expected)
      $fatal(1, "Expected STATUS=%h got %h", expected, status_word);
  endtask

  task automatic run_tile(input int job);
    logic [31:0] status_word, word_data;
    write_word(CONTROL, 1, 4'b0001, 0);
    expect_status(32'h1);
    if (job == 0) begin
      access(0, RESULTS, 0, 0, 1, 0, word_data);
      write_word(0, 0, 4'hf, 1);
      write_word(CONTROL, 1, 4'hf, 1);
    end
    status_word = 1;
    for (int poll = 0; poll < 64 && status_word[0]; poll++)
      access(0, STATUS, 0, 0, 0, 0, status_word);
    if (status_word !== 32'h2)
      $fatal(1, "Expected DONE after job %0d, got %h", job, status_word);
    for (int lane = 0; lane < 16; lane++) begin
      access(0, RESULTS + 4*lane, 0, 0, 0, lane == 0 ? 3 : 0, word_data);
      $display("MORPHCORE_MMIO_RESULT %0d %0d %08h", job, lane, word_data);
    end
    expect_status(32'h2);
  endtask

  initial begin
    repeat (2) @(negedge clk);
    if ({req_ready, rsp_valid} !== 2'b00) $fatal(1, "Interface active during reset");
    rst_n = 1;
    expect_status(0);
    access(0, RESULTS, 0, 0, 1, 1, value);
    access(0, 32'h0001_0014, 0, 0, 1, 0, value);
    access(0, STATUS + 1, 0, 0, 1, 0, value);
    write_word(STATUS, 0, 4'hf, 1);
    write_word(CONTROL, 1, 4'b0010, 0);
    expect_status(0);

    write_word(0, A0, 4'hf, 0);
    write_word(4, B0, 4'hf, 0);
    write_word(8, A1, 4'hf, 0);
    write_word(12, B1, 4'hf, 0);
    run_tile(0);

    // Change just A[0][0] from 1 to -128 and preserve the other bytes.
    write_word(0, 32'h00000080, 4'b0001, 0);
    run_tile(1);

    // Abort a third computation and check that any old result is invalidated.
    write_word(CONTROL, 1, 4'b0001, 0);
    expect_status(1);
    rst_n = 0;
    repeat (2) @(negedge clk);
    rst_n = 1;
    expect_status(0);
    access(0, RESULTS, 0, 0, 1, 0, value);
    $display("MORPHCORE_MMIO_RTL_PASSED");
    $finish;
  end

  initial begin
    repeat (500) @(posedge clk);
    $fatal(1, "MMIO test timeout");
  end
endmodule
