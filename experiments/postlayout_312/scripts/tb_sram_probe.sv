`timescale 1ns/1ps

module sram_probe_dut (
    input wire clk, ce, we,
    input wire [7:0] addr,
    input wire [31:0] din,
    output wire [31:0] dout
);
    sram22_256x32m4w8 ram (.clk(clk), .rstb(1'b1), .ce(ce), .we(we),
                       .wmask(4'hf), .addr(addr), .din(din), .dout(dout));
endmodule

module tb_sram_probe;
    reg clk = 0;
    reg ce = 0, we = 0;
    reg [7:0] addr = 0;
    reg [31:0] din = 0;
    wire [31:0] dout;
    realtime clk_posedge;
    reg measure_edge = 0;
    integer observed = 0;
    integer delta_ps;

    sram_probe_dut dut (.clk(clk), .ce(ce), .we(we), .addr(addr), .din(din), .dout(dout));
    always #6.25 clk = ~clk;
    always @(posedge clk) clk_posedge = $realtime;

    always @(dout[0]) if (measure_edge) begin
        delta_ps = $rtoi((($realtime - clk_posedge) * 1000) + 0.5);
        $display("SRAM_BANK0_CLK_TO_DOUT0 value=%b delay_ps=%0d", dout[0], delta_ps);
        if (dout[0] === 1'b1 && delta_ps == 3347) observed = observed + 1;
        else if (dout[0] === 1'b0 && delta_ps == 3373) observed = observed + 1;
        else $fatal(1, "Did not observe the expected SRAM SDF path");
    end

    initial begin
        @(negedge clk);
        ce = 1; we = 1; addr = 0; din = 0;
        @(negedge clk);
        addr = 1; din = 1;
        @(negedge clk);
        we = 0; addr = 0;
        @(posedge clk); #5;
        if (dout !== 0) $fatal(1, "Initial SRAM word mismatch");
        @(negedge clk);
        measure_edge = 1; addr = 1;
        @(negedge clk);
        addr = 0;
        @(negedge clk);
        if (observed != 2) $fatal(1, "Both SRAM polarities must be observed");
        $display("SRAM_SDF_PROBE_PASS");
        $finish;
    end
endmodule
