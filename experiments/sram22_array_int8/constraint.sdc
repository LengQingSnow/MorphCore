current_design morphcore_sram_int8_k2

create_clock -name core_clock -period 10.0 [get_ports clk]
set data_inputs [get_ports {rst_n mem_wr_valid mem_wr_addr* mem_wr_data* mem_wr_mask* start_valid out_ready}]
set_input_delay -clock core_clock -max 2.0 $data_inputs
set_input_delay -clock core_clock -min 0.0 $data_inputs
set_output_delay -clock core_clock -max 2.0 [all_outputs]
set_output_delay -clock core_clock -min 0.0 [all_outputs]
