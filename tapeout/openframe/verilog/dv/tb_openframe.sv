`timescale 1ns/1ps
`default_nettype none
// External transactions only. No force, preload or hierarchical writes.
module tb_openframe;
    localparam integer DIV = 32;
    integer half_ps = 10000;
    integer max_cycles = 160000;
    integer cycles = 0;
    integer bytes_seen = 0;
    integer checks = 0;
    integer credits = 0;
    integer sent = 0;
    integer uart_fd;
    integer i;
    realtime bit_ns;
    reg clk = 0;
    reg rst_n = 1;
    reg porb = 1;
    reg [7:0] gpio_stim = 8'h00;
    reg rx_drive = 1'bz;
    reg [7:0] byte_seen;
    string line, expected;
    wire [43:0] pads_in, pads_out, oeb, inp_dis;
    wire [43:0] ib_mode, vtrip, slow, holdover, analog_en, analog_sel, analog_pol;
    wire [43:0] dm2, dm1, dm0;
    wire [43:0] external_pad;
    wire [43:0] analog_io, analog_noesd;
    wire tx = external_pad[40];
    wire [7:0] gpio_obs = external_pad[16:9];
    supply1 vcc;
    supply0 gnd;
    assign external_pad[0] = clk;
    assign {external_pad[8:6],external_pad[39],external_pad[5],
            external_pad[36],external_pad[3:2]} = gpio_stim;
    assign external_pad[37] = rx_drive;

`ifdef FULL_FRAME
    // The full harness adapter instantiates the original, pinned OpenFrame top.
    `include "frame_adapter.svh"
`else
    // A digital approximation of the used drive modes, including the weak RX pull.
    for (genvar p=0; p<44; p=p+1) begin : pad_model
        wire [2:0] dm = {dm2[p],dm1[p],dm0[p]};
        assign (strong1,strong0) external_pad[p] = (!oeb[p] && dm==3'b110) ? pads_out[p] : 1'bz;
        assign (pull1,pull0) external_pad[p] = (!oeb[p] && dm==3'b111) ? pads_out[p] : 1'bz;
        assign pads_in[p] = inp_dis[p] ? 1'b0 : external_pad[p];
    end
    openframe_project_wrapper dut (
`ifdef TB_POWER_PINS
        .vdda(vcc), .vdda1(vcc), .vdda2(vcc), .vssa(gnd), .vssa1(gnd), .vssa2(gnd),
        .vccd(vcc), .vccd1(vcc), .vccd2(vcc), .vssd(gnd), .vssd1(gnd), .vssd2(gnd),
        .vddio(vcc), .vssio(gnd),
`endif
        .porb_h(porb), .porb_l(porb), .por_l(!porb), .resetb_h(rst_n), .resetb_l(rst_n),
        .mask_rev(32'b0), .gpio_in(pads_in), .gpio_in_h(pads_in),
        .gpio_out(pads_out), .gpio_oeb(oeb), .gpio_inp_dis(inp_dis),
        .gpio_ib_mode_sel(ib_mode), .gpio_vtrip_sel(vtrip), .gpio_slow_sel(slow),
        .gpio_holdover(holdover), .gpio_analog_en(analog_en), .gpio_analog_sel(analog_sel),
        .gpio_analog_pol(analog_pol), .gpio_dm2(dm2), .gpio_dm1(dm1), .gpio_dm0(dm0),
        .analog_io(analog_io), .analog_noesd_io(analog_noesd),
        .gpio_loopback_one({44{1'b1}}), .gpio_loopback_zero({44{1'b0}})
    );
    `define CORE dut.mprj
`endif

    // Read-only probes on the *real* SRAM22 inputs. They observe all nine
    // destination writes and both DMA completions before the first inference.
`ifdef GL_CORE
    `define ACT_RAM `CORE.\memory.g_bank[4].u_mem
    `define WGT_RAM `CORE.\memory.g_bank[8].u_mem
`else
    `define ACT_RAM `CORE.memory.g_bank[4].u_mem
    `define WGT_RAM `CORE.memory.g_bank[8].u_mem
`endif
    integer writes = 0;
    integer dma_count = 0;
    reg prev_done = 0;
    function automatic [31:0] payload(input integer k);
        case (k)
            0: payload = 32'h0000fc01;
            1: payload = 32'h000005fe;
            2: payload = 32'h00000603;
            3: payload = 32'h04fd0201;
            4: payload = 32'h000100ff;
            5: payload = 32'h01030102;
            6: payload = 32'h00000005;
            7: payload = 32'h000000fe;
            8: payload = 32'h00000001;
            default: payload = 32'hxxxxxxxx;
        endcase
    endfunction
    task automatic check_write(input integer bank, input [7:0] addr,
                               input [3:0] wmask, input [31:0] data);
        integer exp_bank, exp_addr;
        begin
            exp_bank = writes < 3 ? 4 : 8;
            exp_addr = writes < 3 ? writes : writes - 3;
            if (writes>=9 || bank!=exp_bank || addr!==exp_addr[7:0] || wmask!==4'hf || data!==payload(writes))
                $fatal(1,"Bad DMA write %0d bank=%0d addr=%02h mask=%h data=%h",writes,bank,addr,wmask,data);
            $display("DMA_WRITE cycle=%0d bank=%0d word=%0d mask=%h data=%08h",cycles,bank,addr,wmask,data);
            writes = writes + 1;
        end
    endtask
    always @(posedge `ACT_RAM .clk)
        if (checks<3 && `ACT_RAM .rstb && `ACT_RAM .ce && `ACT_RAM .we)
            check_write(4,`ACT_RAM .addr,`ACT_RAM .wmask,`ACT_RAM .din);
    always @(posedge `WGT_RAM .clk)
        if (checks<3 && `WGT_RAM .rstb && `WGT_RAM .ce && `WGT_RAM .we)
            check_write(8,`WGT_RAM .addr,`WGT_RAM .wmask,`WGT_RAM .din);
    always @(negedge clk) begin
        if (rst_n && checks<3 && cycles>1) begin
            if (`CORE.derror !== 1'b0) $fatal(1,"DMA error or X at cycle %0d",cycles);
            if (`CORE.ddone && !prev_done) begin
                dma_count = dma_count + 1;
                if (dma_count>2 || writes!=(dma_count==1 ? 3 : 9))
                    $fatal(1,"DMA completion %0d with %0d writes",dma_count,writes);
                $display("DMA_DONE cycle=%0d transfer=%0d total_bytes=%0d",cycles,dma_count,writes*4);
            end
            prev_done = `CORE.ddone;
        end
    end
`ifdef WATCH_SDF
    realtime clock_edge;
    reg observed_sram = 0;
    always @(posedge clk) clock_edge = $realtime;
    always @(posedge `ACT_RAM .clk)
        if (!observed_sram && `ACT_RAM .ce && `ACT_RAM .rstb) begin
            if ($realtime<=clock_edge) $fatal(1,"No clock delay observed at SRAM22");
            $display("SDF_PROBE pad0_to_bank4_clk_ps=%0.0f",($realtime-clock_edge)*1000.0);
            observed_sram = 1;
        end
`endif
`undef ACT_RAM
`undef WGT_RAM

    task automatic check_controls;
        integer p;
        reg [4:0] mode;
        begin
            for (p=0; p<44; p=p+1) begin
                // {DM[2:0], input_disable, output_enable_bar}
                case (p)
                    0,2,3,5,6,7,8,36,39: mode = 5'b00101;
                    9,10,11,12,13,14,15,16,40: mode = 5'b11010;
                    37: mode = 5'b11100;
                    default: mode = 5'b00011;
                endcase
                if ({dm2[p],dm1[p],dm0[p],inp_dis[p],oeb[p]} !== mode)
                    $fatal(1,"pad %0d DM/INP_DIS/OEB expected %b got %b",p,mode,
                         {dm2[p],dm1[p],dm0[p],inp_dis[p],oeb[p]});
                if ({ib_mode[p],vtrip[p],slow[p],holdover[p],analog_en[p],analog_sel[p],analog_pol[p]} !== 7'b0)
                    $fatal(1,"pad %0d unexpected auxiliary control",p);
                if (mode[0] && pads_out[p] !== 1'b0)
                    $fatal(1,"pad %0d output data is not parked low",p);
            end
            if (pads_out[37] !== 1'b1 || external_pad[37] !== 1'b1)
                $fatal(1,"RX pull-up missing");
        end
    endtask

    initial begin
        if (!$value$plusargs("half_ps=%d", half_ps)) half_ps = 10000;
        if (!$value$plusargs("cycles=%d", max_cycles)) max_cycles = 160000;
        bit_ns = (2.0*half_ps*DIV)/1000.0;
        $display("CLOCK period_ps=%0d UART 8N1 divisor=%0d bit_ns=%0.3f timeout_cycles=%0d",2*half_ps,DIV,bit_ns,max_cycles);
        forever #(half_ps/1000.0) clk = ~clk;
    end
    always @(posedge clk) begin
        cycles = cycles + 1;
        if (cycles >= max_cycles)
            $fatal(1,"Timeout cycles=%0d lines=%0d tx_bytes=%0d rx_bytes=%0d credits=%0d",
                     cycles,checks,bytes_seen,sent,credits);
    end

    initial begin
        uart_fd = $fopen("uart.log","wb");
        if (!uart_fd) $fatal(1,"Cannot create uart.log");
        #1 rst_n = 0;
        porb = 0;
        repeat (5) @(negedge clk);
        porb = 1;
`ifdef FULL_FRAME
        repeat (100) @(negedge clk);
`endif
        repeat (5) @(negedge clk);
        check_controls();
        if (gpio_obs !== 8'h00 || tx !== 1'b1)
            $fatal(1,"Reset outputs GPIO=%02h TX=%b",gpio_obs,tx);
        // Walk each input before releasing reset, including both RX logic levels.
        for (i=0; i<8; i=i+1) begin
            gpio_stim = 8'h01 << i;
            rx_drive = i[0];
            @(negedge clk);
            if (`CORE.gpio_i !== gpio_stim || `CORE.uart_rx_i !== rx_drive || `CORE.rst_ni !== 0)
                $fatal(1,"GPIO/RX/reset pin routing failed for input bit %0d",i);
        end
        gpio_stim = 8'h3c;
        rx_drive = 1'bz;
        repeat (5) @(negedge clk);
        check_controls();
        if (`CORE.gpio_i !== 8'h3c || `CORE.uart_rx_i !== 1'b1)
            $fatal(1,"GPIO or floating RX input routing failed");
        $display("PADS_PASS pads=44 walking_gpio_inputs=8 rx_pull=1 reset_gpio=00 idle_tx=1");
        #1 rst_n = 1;
    end

    task automatic receive_byte(output reg [7:0] data);
        integer b;
        begin
            @(negedge tx);
            #(bit_ns/2.0);
            if (tx !== 1'b0) $fatal(1,"UART invalid start at %t",$realtime);
            for (b=0; b<8; b=b+1) begin
                #(bit_ns);
                if (tx !== 1'b0 && tx !== 1'b1) $fatal(1,"UART unknown bit at %t",$realtime);
                data[b] = tx;
            end
            #(bit_ns);
            if (tx !== 1'b1) $fatal(1,"UART invalid stop at %t",$realtime);
            bytes_seen = bytes_seen + 1;
        end
    endtask

    initial begin
        @(negedge rst_n);
        @(posedge rst_n);
        line = "";
        forever begin
            receive_byte(byte_seen);
            if (gpio_obs !== 8'h51) $fatal(1,"GPIO[7:0] output expected 51 got %02h",gpio_obs);
            if (checks < 3) begin
                $fwrite(uart_fd,"%c",byte_seen);
                if (byte_seen == 8'h0a) begin
                    $fflush(uart_fd);
                    case (checks)
                        0: expected = "GPIO 0000003c";
                        1: expected = "GEMM 00000009 00000005 00000004 00000007 0000000c 00000003 fffffffe 00000023 fffffff6 ffffffe8";
                        2: expected = "BOOT OK";
                    endcase
                    $display("UART cycle=%0d ns=%0.3f %s",cycles,$realtime,line);
                    if (line != expected) $fatal(1,"UART expected '%s' got '%s'",expected,line);
                    checks = checks + 1;
                    line = "";
                end else begin
                    line = {line,byte_seen};
                    if (line.len() > 100) $fatal(1,"Unexpected UART line length");
                end
            end else begin
                if (byte_seen !== 8'he1) $fatal(1,"Expected credit e1 got %02h",byte_seen);
                credits = credits + 1;
                $display("CREDIT cycle=%0d id=%0d byte=e1 rx_sent=%0d",cycles,credits,sent);
                if (credits == 2) begin
                    if (sent != 32) $fatal(1,"Early second credit after %0d bytes",sent);
                    check_controls();
                    if (writes != 9 || dma_count != 2) $fatal(1,"DMA observations incomplete");
                    $display("DMA_PASS transfers=2 bank4_words=3 bank8_words=6 bytes=36");
                    $fclose(uart_fd);
                    $display("OPENFRAME_BOOT_PASS checks=3 gemm_words=10 gpio_in=3c gpio_out=51 rx_bytes=32 credits=2 tx_bytes=%0d cycles=%0d",bytes_seen,cycles);
                    $finish;
                end
            end
        end
    end

    initial begin : peer
        integer k,b;
        reg [7:0] data;
        wait (credits == 1);
        #(2.0*bit_ns);
        // A valid first block of the firmware protocol. Requesting the next
        // block requires consuming all 32 bytes and accepting the header.
        for (k=0; k<32; k=k+1) begin
            case (k)
                0: data = "M";
                1: data = "C";
                2,3: data = 1;  // version 1, INT8
                4,5: data = 0;  // shifts
                default: data = 8'ha5 ^ k;
            endcase
            rx_drive = 0;
            #(bit_ns);
            for (b=0; b<8; b=b+1) begin
                rx_drive = data[b];
                #(bit_ns);
            end
            rx_drive = 1;
            #(bit_ns);
            sent = sent + 1;
        end
        rx_drive = 1'bz;
    end
endmodule
`undef CORE
`default_nettype wire
