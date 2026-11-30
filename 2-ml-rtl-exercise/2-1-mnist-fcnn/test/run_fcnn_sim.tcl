set script_dir [file dirname [file normalize [info script]]]
set exercise_dir [file normalize [file join $script_dir ..]]
set build_dir [file join $exercise_dir build mnist-fcnn-sim]
set rtl_dir [file join $exercise_dir sources]
set sim_dir [file join $exercise_dir sim]
set tb [file join $sim_dir fcnn_tb.v]
set top fcnn_tb
set wave 0
set wave_dir [file join $exercise_dir artifacts]
if {[llength $argv] >= 2 && [lindex $argv 0] eq "--wave"} { set wave 1; set wave_dir [lindex $argv 1] }
file mkdir $build_dir
create_project -force mnist-fcnn-sim $build_dir -part xc7z010clg400-1
set_property target_language Verilog [current_project]
set files [concat [glob -nocomplain [file join $rtl_dir *.v]] [glob -nocomplain [file join $rtl_dir generated *.v]]]
add_files -fileset sources_1 $files
add_files -fileset sim_1 -norecurse $tb
set_property top $top [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
set xsim_dir [file join $build_dir mnist-fcnn-sim.sim sim_1 behav xsim]
file mkdir $xsim_dir
foreach m [glob -nocomplain [file join $sim_dir *.mem]] { file copy -force $m [file join $xsim_dir [file tail $m]] }
file mkdir [file join $xsim_dir mem]
foreach m [glob -nocomplain [file join $rtl_dir mem *.mem]] { file copy -force $m [file join $xsim_dir mem [file tail $m]] }
launch_simulation -simset sim_1 -mode behavioral
if {$wave} { file mkdir $wave_dir; log_wave -r /*; }
run 5 ms
catch {close_sim}
if {$wave} { catch {file copy -force [file join $xsim_dir ${top}_behav.wdb] [file join $wave_dir ${top}_behav.wdb]} }
set simlog [file join $xsim_dir simulate.log]
set text ""
if {[file exists $simlog]} { set fp [open $simlog r]; set text [read $fp]; close $fp }
if {[string first "FAIL" $text] >= 0} { puts stderr "Simulation self-check failed (FAIL)"; exit 1 }
if {[string first {$finish} $text] < 0 && [string first "FINAL" $text] < 0} { puts stderr "Simulation self-check failed (no completion)"; exit 1 }
puts "SIMULATION_PASS 2-1-mnist-fcnn"
exit
