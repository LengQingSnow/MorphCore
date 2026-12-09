set p /OpenROAD-flow-scripts/flow/platforms/sky130hd
read_lef $p/lef/sky130_fd_sc_hd.tlef
read_lef $p/lef/sky130_fd_sc_hd_merged.lef
read_liberty $::env(LIB)
read_verilog $::env(V)-sta.v
link_design ibex_register_file_ff
create_clock -name clk -period 10 [get_ports clk_i]
set inputs [get_ports {raddr_a_i* raddr_b_i* waddr_a_i* wdata_a_i* we_a_i rst_ni}]
set_input_delay -clock clk 0 $inputs
set_output_delay -clock clk 0 [all_outputs]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_4 -pin X [get_ports {raddr_a_i* raddr_b_i*}]
set_load 0.020 [get_ports {rdata_a_o* rdata_b_o*}]
foreach p {a b} {
  puts "READ_PORT $p"
  report_checks -from [get_ports raddr_${p}_i*] -to [get_ports rdata_${p}_o*] -path_delay max -digits 5
  puts "READ_PORT_BIT2 $p"
  report_checks -from [get_ports raddr_${p}_i\[2\]] -to [get_ports rdata_${p}_o*] -path_delay max -digits 5
}
