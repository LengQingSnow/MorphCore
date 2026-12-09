create_clock -name core_clock -period 10.0 [get_ports clk_i]
# Project boundary assumptions for the 100 MHz core. Actual board I/O timing is separate.
set data_inputs [get_ports {rst_ni uart_rx_i gpio_i*}]
set_input_delay -clock core_clock -max 2.0 $data_inputs
set_input_delay -clock core_clock -min 0.0 $data_inputs
set_output_delay -clock core_clock -max 2.0 [all_outputs]
set_output_delay -clock core_clock -min 0.0 [all_outputs]
