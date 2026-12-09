set platform $::env(PLATFORM)
read_lef $platform/lef/sky130_fd_sc_hd.tlef
read_lef $platform/lef/sky130_fd_sc_hd_merged.lef
read_liberty $::env(LIB)
# The OpenSTA structural Verilog parser in this image rejects signed net declarations.
# All arithmetic is mapped to library gates; on these declarations signed changes no wires.
set f [open mapped.v r]
set verilog [read $f]
close $f
regsub -all -line {^([ \t]*(wire|input|output) +)signed +} $verilog {\1} verilog
set f [open sta_mapped.v w]
puts $f $verilog
close $f
read_verilog sta_mapped.v
link_design precision_dot_mmio
create_clock -name clk -period 10 [get_ports clk_i]
set inputs [lsearch -all -inline -not -exact [all_inputs] [lindex [get_ports clk_i] 0]]
set_input_delay -clock clk -max 2.0 $inputs
set_input_delay -clock clk -min 0.0 $inputs
set_output_delay -clock clk -max 2.0 [all_outputs]
set_output_delay -clock clk -min 0.0 [all_outputs]
report_checks -path_delay max -digits 4
report_worst_slack -max -digits 4
report_tns -max -digits 4
read_vcd -scope tb_precision/dut workload.vcd
report_activity_annotation
report_power -digits 6
