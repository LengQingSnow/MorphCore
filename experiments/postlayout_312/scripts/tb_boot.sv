`timescale 1ns/1ps

module tb_boot;
    localparam integer CLKS_PER_BIT = 32;
    localparam realtime HALF_PERIOD = 6.250;
    localparam realtime BIT_TIME = 2 * HALF_PERIOD * CLKS_PER_BIT;
    reg clk = 1'b0;
    reg reset_n = 1'b1;
    wire tx;
    wire [7:0] gpio_out;
    string sdf_path;
    string uart_path;
    integer uart_file;
    integer checks = 0;
    integer index;
    reg [7:0] uart_byte;
    string line;
    string expected;

    morphcore_soc dut (
        .clk_i(clk), .rst_ni(reset_n), .uart_rx_i(1'b1), .uart_tx_o(tx),
        .gpio_i(8'h3c), .gpio_o(gpio_out)
    );

    always #(HALF_PERIOD) clk = ~clk;

    initial begin
        if (!$value$plusargs("uart=%s", uart_path))
            $fatal(1, "Specify +uart=<path>");
        uart_file = $fopen(uart_path, "w");
        if (!uart_file)
            $fatal(1, "Cannot open UART log");
`ifdef __ICARUS__
        if ($value$plusargs("sdf=%s", sdf_path)) begin
            $display("Annotating %s", sdf_path);
            $sdf_annotate(sdf_path, dut);
        end
`endif
        #1 reset_n = 1'b0;
        repeat (5) @(negedge clk);
        #1 reset_n = 1'b1;
    end

    initial begin
        @(negedge reset_n);
        @(posedge reset_n);
        line = "";
        forever begin
            @(negedge tx);
            #(BIT_TIME / 2);
            if (tx !== 1'b0)
                $fatal(1, "UART start bit invalid at %0t", $realtime);
            for (index = 0; index < 8; index = index + 1) begin
                #(BIT_TIME);
                if (tx !== 1'b0 && tx !== 1'b1)
                    $fatal(1, "Unknown UART data bit at %0t", $realtime);
                uart_byte[index] = tx;
            end
            #(BIT_TIME);
            if (tx !== 1'b1)
                $fatal(1, "UART stop bit invalid at %0t", $realtime);
            $fwrite(uart_file, "%c", uart_byte);
            if (uart_byte == 8'h0a) begin
                $fflush(uart_file);
                case (checks)
                    0: expected = "GPIO 0000003c";
                    1: expected = "GEMM 00000009 00000005 00000004 00000007 0000000c 00000003 fffffffe 00000023 fffffff6 ffffffe8";
                    2: expected = "BOOT OK";
                    default: $fatal(1, "Unexpected UART line");
                endcase
                $display("UART at %0.3f ns: %s", $realtime, line);
                if (line != expected)
                    $fatal(1, "UART mismatch: expected '%s', got '%s'", expected, line);
                checks = checks + 1;
                if (checks == 3) begin
                    $fclose(uart_file);
                    $display("POSTLAYOUT_BOOT_PASS checks=3 gemm_words=10 finish_ns=%0.3f", $realtime);
                    $finish;
                end
                line = "";
            end else begin
                line = {line, uart_byte};
            end
        end
    end

    initial begin
        #2000000;
        $fatal(1, "Timeout after 160000 cycles: checks=%0d", checks);
    end
`ifdef WATCH_TIMING
    reg reported_root = 0;
    reg reported_buffer = 0;
    reg reported_sram = 0;
    realtime edge_at;
    realtime sram_edge_at;
    always @(posedge clk) if (!reported_root) edge_at = $realtime;
    always @(posedge dut.clkbuf_0_clk_i.A) if (!reported_root) begin
        reported_root = 1;
        $display("TIMING_PROBE clk_i_to_root_A_ps=%0.0f", ($realtime - edge_at) * 1000);
    end
    always @(posedge dut.clkbuf_0_clk_i.X) if (!reported_buffer) begin
        reported_buffer = 1;
        $display("TIMING_PROBE clk_i_to_root_X_ps=%0.0f", ($realtime - edge_at) * 1000);
    end
    always @(posedge dut.\memory.g_bank[0].u_mem .clk) sram_edge_at = $realtime;
    always @(dut.\memory.g_bank[0].u_mem .dout[0]) begin
        if (!reported_sram && (dut.\memory.g_bank[0].u_mem .dout[0] === 1'b0 ||
                              dut.\memory.g_bank[0].u_mem .dout[0] === 1'b1)) begin
            reported_sram = 1;
            $display("TIMING_PROBE sram_bank0_clk_to_dout0_ps=%0.0f", ($realtime - sram_edge_at) * 1000);
        end
    end
`endif
endmodule
