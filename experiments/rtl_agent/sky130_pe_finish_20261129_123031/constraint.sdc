current_design reconfigurable_pe_multicycle

set clk_name core_clock
set clk_period 10.0
set clk_port [get_ports clk]
create_clock -name $clk_name -period $clk_period $clk_port

# Baseline external I/O budget in ns. Max uses 20% of the reference period.
# Min is zero until the external launch and hold budgets are specified.
set io_delay_max [expr {$clk_period * 0.2}]
set io_delay_min 0.0

# The synchronous rst_n is timed along with the other non-clock inputs.
set non_clock_inputs [lsearch -all -inline -not -exact [all_inputs] [lindex $clk_port 0]]
set_input_delay -clock $clk_name -max $io_delay_max $non_clock_inputs
set_input_delay -clock $clk_name -min $io_delay_min $non_clock_inputs
set_output_delay -clock $clk_name -max $io_delay_max [all_outputs]
set_output_delay -clock $clk_name -min $io_delay_min [all_outputs]
