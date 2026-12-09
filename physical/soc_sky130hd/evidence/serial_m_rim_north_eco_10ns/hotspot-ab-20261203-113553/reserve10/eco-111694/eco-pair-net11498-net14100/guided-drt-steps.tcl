set out /out/guided-a-20261204
set flow /orfs-flow/flow
read_liberty $flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /out/candidate-upper.odb
read_sdc /checkpoint/4_cts.sdc
source $flow/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
read_guides $out/guide-a.guide
set run $out/steps
file mkdir $run/snapshots
proc status_file {path value} {
    set f [open $path.tmp w]
    puts $f $value
    close $f
    file rename -force $path.tmp $path
}
proc await_token {path allowed} {
    while {![file exists $path]} {after 1000}
    set f [open $path r]
    set value [string trim [read $f]]
    close $f
    if {$value ni $allowed} {error "Invalid decision in $path"}
    return $value
}
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $run/snapshots
detailed_route -single_step_dr -no_pin_access -output_drc $run/route_drc.rpt -drc_report_iter_step 1 -verbose 1
puts "GUIDED_STEP_ENGINE_READY"
flush stdout
for {set n 1} {$n<=6} {incr n} {
    set offset [expr {-(($n-1)%5)}]
    puts "GUIDED_ROUND_BEGIN $n [clock seconds]"
    flush stdout
    drt::step_dr 5 $offset 3 8 16 16 0.95 0 1
    set count [detailed_route_num_drvs]
    set snapshot $run/snapshots/drt_iter[expr {$n-1}].odb
    if {![file exists $snapshot] || [file size $snapshot]<100000000} {
        error "No valid iteration snapshot for completed round $n"
    }
    status_file $run/round-$n.ready "$n $count $snapshot"
    puts "GUIDED_ROUND_READY $n $count [clock seconds]"
    flush stdout
    if {$n==1} {
        set decision [await_token $run/decision-1.txt {continue hold}]
        if {$decision eq "hold"} {
            status_file $run/hold.ready "first-round-not-accepted $n $count"
            set decision [await_token $run/resume-after-hold.txt {continue finish}]
            if {$decision eq "finish"} {break}
        }
    }
    if {$count==0 || $n==6} {
        status_file $run/hold.ready "planned-stop $n $count"
        puts "GUIDED_HOLD $n $count"
        flush stdout
        await_token $run/leave-hold.txt {finish}
        break
    }
}
drt::step_end
write_db $run/detailed-last.odb
