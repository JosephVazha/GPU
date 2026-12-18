# Run with: vivado -mode batch -source xc7_vivado.tcl -tclargs PART SRC WRAPPER OUT PERIOD IMPLEMENT
lassign $argv part src wrapper out period implement
if {[llength [get_parts -quiet $part]] != 1} {
    error "Unknown or unavailable full Vivado part: $part"
}
file mkdir $out
# Apply the same clock constraint for all configurations. OOC excludes board I/O.
set xdc [file join $out clock.xdc]
set fp [open $xdc w]
puts $fp "create_clock -name accel_clk -period $period \[get_ports clk\]"
close $fp
read_verilog -sv [file join $src regression_system.sv]
read_verilog -sv $wrapper
read_xdc $xdc
synth_design -top regression_top -part $part -mode out_of_context -include_dirs [list $src]
report_utilization -file [file join $out synth_utilization.rpt]
report_timing_summary -file [file join $out synth_timing.rpt]
write_checkpoint -force [file join $out synth.dcp]
if {$implement} {
    opt_design
    place_design
    route_design
    report_utilization -file [file join $out route_utilization.rpt]
    report_timing_summary -file [file join $out route_timing.rpt]
    report_route_status -file [file join $out route_status.rpt]
    set paths [get_timing_paths -delay_type max -max_paths 1 -nworst 1]
    set fp [open [file join $out route_setup_slack.txt] w]
    if {[llength $paths] > 0} {
        puts $fp [get_property SLACK [lindex $paths 0]]
    } else {
        puts $fp "unavailable"
    }
    close $fp
    write_checkpoint -force [file join $out routed.dcp]
}
