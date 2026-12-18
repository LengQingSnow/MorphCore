(* blackbox *) module morphcore_soc (
    inout VDD, VSS,
    input clk_i, rst_ni, uart_rx_i,
    output uart_tx_o,
    input [7:0] gpio_i,
    output [7:0] gpio_o
);
endmodule
