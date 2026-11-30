set script_dir [file dirname [file normalize [info script]]]
set exercise_dir [file normalize [file join $script_dir ..]]
set build_dir [file join $exercise_dir build quantization-sim]
set hls_hdl [file join $exercise_dir components/pitaya_hls_component/pitaya_hls_component/myproject/hdl/verilog]
set sim_dir [file join $exercise_dir sim]
set tb [file join $sim_dir myproject_tb.v]
set top myproject_tb
set wave 0
set wave_dir [file join $exercise_dir artifacts]
if {[llength $argv] >= 2 && [lindex $argv 0] eq "--wave"} { set wave 1; set wave_dir [lindex $argv 1] }
file mkdir $build_dir
create_project -force quantization-sim $build_dir -part xc7z010clg400-1
set_property target_language Verilog [current_project]
add_files -fileset sources_1 [glob -nocomplain [file join $hls_hdl *.v]]
add_files -fileset sim_1 -norecurse $tb
set_property top $top [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
launch_simulation -simset sim_1 -mode behavioral
if {$wave} { file mkdir $wave_dir; log_wave -r /*; }
run 5 ms
catch {close_sim}
set xsim_dir [file join $build_dir quantization-sim.sim sim_1 behav xsim]
if {$wave} {
  catch {file copy -force [file join $xsim_dir ${top}_behav.wdb] [file join $wave_dir ${top}_behav.wdb]}
}
set simlog [file join $xsim_dir simulate.log]
set text ""
if {[file exists $simlog]} { set fp [open $simlog r]; set text [read $fp]; close $fp }
if {[string first "FAIL" $text] >= 0} { puts stderr "Simulation self-check failed (FAIL)"; exit 1 }
if {[string first {$finish} $text] < 0 && [string first "FINAL" $text] < 0} { puts stderr "Simulation self-check failed (no completion)"; exit 1 }
puts "SIMULATION_PASS quantization"
exit
