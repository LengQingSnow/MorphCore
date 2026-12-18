###############################################################################
# Created by write_sdc
###############################################################################
current_design morphcore_soc
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name core_clock -period 20.000000 [get_ports {clk_i}]
set_propagated_clock [get_clocks {core_clock}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[0]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[0]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[1]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[1]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[2]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[2]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[3]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[3]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[4]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[4]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[5]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[5]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[6]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[6]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_i[7]}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_i[7]}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {rst_ni}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {rst_ni}]
set_input_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {uart_rx_i}]
set_input_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {uart_rx_i}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[0]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[0]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[1]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[1]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[2]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[2]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[3]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[3]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[4]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[4]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[5]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[5]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[6]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[6]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {gpio_o[7]}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {gpio_o[7]}]
set_output_delay 0.0000 -clock [get_clocks {core_clock}] -min -add_delay [get_ports {uart_tx_o}]
set_output_delay 2.0000 -clock [get_clocks {core_clock}] -max -add_delay [get_ports {uart_tx_o}]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################

set_load 0.037500 [get_ports {gpio_o[*] uart_tx_o}]
set_driving_cell -lib_cell sky130_fd_io__top_gpiov2 -from_pin PAD -pin IN -input_transition_rise 0.20 -input_transition_fall 0.20 [get_ports {clk_i uart_rx_i gpio_i[*]}]
set_driving_cell -lib_cell sky130_fd_sc_hvl__lsbufhv2lv_1 -from_pin A -pin X -input_transition_rise 0.20 -input_transition_fall 0.20 [get_ports rst_ni]
