proc check_leaf_interfaces {{pvt {}}} {
  set args {}
  set n_args {}
  if {$pvt ne ""} {
    set args [list -scenes $pvt]
    set n_args [list -scene $pvt]
    puts "LEAF_SCENE $pvt"
  }
  set cnt 0
  foreach inst [[ord::get_db_block] getInsts] {
    if {[[$inst getMaster] getName] ne "morph_leaf_x32"} {continue}
    set name [$inst getName]
    set net [[$inst findITerm X] getNet]
    set targets {}
    foreach pin [$net getITerms] {
      if {[$pin getIoType] ne "INPUT"} {continue}
      lappend targets [list [[$pin getInst] getName] [[$pin getMTerm] getName]]
    }
    if {[llength $targets]!=1} {error "Unexpected leaf fanout $name: $targets"}
    lassign [lindex $targets 0] mem port
    if {$port ni {rstb clk}} {error "Unqualified use on $port"}
    puts "ELECTRICAL_LIMIT $name $mem/$port [$net getName]"
    report_slews {*}$args -digits 7 [get_pins $name/A]
    report_slews {*}$args -digits 7 [get_pins $name/X]
    report_slews {*}$args -digits 7 [get_pins $mem/$port]
    report_net {*}$n_args -digits 7 [$net getName]
    incr cnt
  }
  puts "LEAF_COUNT $cnt"
  if {[opt LEAF 0] && $cnt!=26} {error "Wrong custom leaf count"}
}
