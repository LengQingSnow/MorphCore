create_clock -name core_clock -period 10.0 [get_ports clk]
set data_inputs [get_ports {rst_n job_valid job_m* job_n* job_k* job_a_base* job_b_base* job_precision* job_multiplier* job_shift* job_bias job_relu job_argmax mem_req_ready mem_rsp_valid mem_rsp_error mem_rsp_data* host_req_valid host_req_write host_req_addr* host_req_wdata* host_req_wstrb* host_rsp_ready}]
set_input_delay -clock core_clock -max 2.0 $data_inputs
set_input_delay -clock core_clock -min 0.0 $data_inputs
set_output_delay -clock core_clock -max 2.0 [all_outputs]
set_output_delay -clock core_clock -min 0.0 [all_outputs]
