# Resize the four measured over-capacitance drivers with bigger equivalents.
foreach {name before after} {
  wire225 clkbuf_1 clkbuf_8
  load_slew227 clkbuf_1 clkbuf_8
  _111645_ a21oi_1 a21oi_2
  _072254_ o21ai_2 o21ai_4
} {
  set inst [$block findInst $name]
  if {$inst eq "NULL" || [[$inst getMaster] getName] ne "sky130_fd_sc_hd__$before"} {
    error "Unexpected driver master for $name"
  }
  replace_cell $name sky130_fd_sc_hd__$after
  if {[[$inst getMaster] getName] ne "sky130_fd_sc_hd__$after"} {error "Driver resize failed for $name"}
  puts "ROUND113_RESIZED $name $before $after"
}

# The enabled DFF has no larger equivalent in this platform. Buffer near its
# measured physical location to isolate its two long fanout branches.
set q [get_pins -regexp {^memory\.wdata_q\[19\]\$_DFFE_PP_/Q$}]
if {[llength $q] != 1} {error "Expected the round-113 wdata[19] driver pin"}
set net [get_nets -of_objects $q]
if {[llength $net] != 1} {error "Expected one wdata[19] net"}
insert_buffer -net $net -buffer_cell sky130_fd_sc_hd__buf_8 \
  -location {1288.18 682.72} -buffer_name ROUND113_WDATA19_BUF -net_name ROUND113_WDATA19_NET
puts "ROUND113_BUFFERED [get_full_name [lindex $q 0]]"
