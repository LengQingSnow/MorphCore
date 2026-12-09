`timescale 1ns/1ps
module tb_sram22_probe;
  reg clk = 0;
  always #5 clk = ~clk;

  reg rst_n = 0;
  reg req_valid = 0, req_write = 0;
  reg [7:0] req_addr = 0;
  reg [3:0] req_wmask = 0;
  reg [31:0] req_data = 0;
  wire rsp_valid;
  wire [31:0] rsp_data;
  integer cycle = 0;

  sram22_probe dut (
    .clk(clk), .rst_n(rst_n), .req_valid(req_valid), .req_write(req_write),
    .req_addr(req_addr), .req_wmask(req_wmask), .req_data(req_data),
    .rsp_valid(rsp_valid), .rsp_data(rsp_data)
  );

  task automatic tick(
    input bit reset_n, valid, write_en,
    input [3:0] mask, input [31:0] data,
    input bit expected_valid, input [31:0] expected_data
  );
    @(negedge clk);
    rst_n = reset_n;
    req_valid = valid;
    req_write = write_en;
    req_addr = 8'h42;
    req_wmask = mask;
    req_data = data;
    @(posedge clk);
    #1;
    cycle++;
    if (rsp_valid !== expected_valid)
      $fatal(1, "cycle %0d valid: expected %b got %b", cycle, expected_valid, rsp_valid);
    if (expected_valid && rsp_data !== expected_data)
      $fatal(1, "cycle %0d data: expected %h got %h", cycle, expected_data, rsp_data);
  endtask

  initial begin
    tick(0, 0, 0, 0, 0,             0, 0);
    tick(1, 1, 1, 4'hf, 32'h12345678, 0, 0);
    tick(1, 1, 0, 0, 0,             0, 0);
    tick(1, 1, 1, 4'h5, 32'hAA99BB88, 0, 0);
    tick(1, 1, 0, 0, 0,             1, 32'h12345678);
    tick(1, 1, 0, 0, 0,             0, 0);
    tick(1, 0, 0, 0, 0,             1, 32'h12995688);
    tick(1, 0, 0, 0, 0,             1, 32'h12995688);
    tick(1, 1, 1, 4'hf, 32'hDEADBEEF, 0, 0);
    tick(0, 0, 0, 0, 0,             0, 0);
    tick(1, 1, 0, 0, 0,             0, 0);
    tick(1, 0, 0, 0, 0,             0, 0);
    tick(1, 0, 0, 0, 0,             1, 32'h12995688);
    $display("SRAM22_PROBE_TEST_PASSED cycles=%0d", cycle);
    $finish;
  end
endmodule
