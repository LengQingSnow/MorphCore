# Match the subsystem's 10 ns clock and I/O delays.
create_clock -name core_clock -period 10.0 [get_ports clk]
set data_inputs [get_ports {rst_n req_valid req_write req_addr* req_wdata* req_wstrb* rsp_ready job_valid job_src_addr* result_ready}]
set_input_delay -clock core_clock -max 2.0 $data_inputs
set_input_delay -clock core_clock -min 0.0 $data_inputs
set_output_delay -clock core_clock -max 2.0 [all_outputs]
set_output_delay -clock core_clock -min 0.0 [all_outputs]
