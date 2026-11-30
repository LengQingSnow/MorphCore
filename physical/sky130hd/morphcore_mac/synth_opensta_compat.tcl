# Run the pinned ORFS synthesis, then normalize mapped result ports for
# this OpenSTA Verilog reader. The mapped netlist uses these outputs as bit vectors.
source [file join $::env(SCRIPTS_DIR) synth.tcl]

set mapped_netlist [file join $::env(RESULTS_DIR) 1_1_yosys.v]
set stream [open $mapped_netlist r]
set netlist [read $stream]
close $stream

set changed [regsub -all -line {^([ \t]*(output|wire)[ \t]+)signed[ \t]+(\[35:0\][ \t]+(result|c00|c01|c10|c11);[ \t]*)$} \
    $netlist {\1\3} netlist]
if {$changed > 0} {
  set output [open $mapped_netlist w]
  puts -nonewline $output $netlist
  close $output
  puts "MorphCore OpenSTA compatibility: normalized $changed mapped result declarations."
}
