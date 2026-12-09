// Simulation-only observation point. The synthesis input stays morphcore_soc.
module soc_ab_probe(input clk_i,rst_ni,uart_rx_i, input [7:0] gpio_i,
                    output uart_tx_o, output [7:0] gpio_o, output npu_busy_o);
  morphcore_soc chip(.clk_i, .rst_ni, .uart_rx_i, .uart_tx_o, .gpio_i, .gpio_o);
  assign npu_busy_o = chip.npu.job_busy;
endmodule
