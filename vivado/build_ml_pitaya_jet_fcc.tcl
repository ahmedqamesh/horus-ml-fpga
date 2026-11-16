#*****************************************************************************************
# build_ml_pitaya_jet_fcc.tcl
#
# Build a persistent Vivado project for the jet-tagging FCNN implemented with
# the neuron-lane RTL flow.  The project uses the Red Pitaya Zynq-7010 part.
#
# Usage (from the repository root):
#   vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl
#
# Optional:
#   vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl -tclargs --impl
#   vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl -tclargs --no-bd
#   vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl -tclargs --bd-top
#   vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl -tclargs --no-synth
#
# The project is created in vivado/ml_pitaya_jet_fcc.  Synthesis reports are
# written to sources/rtl/jet_fcnn/jet_utilization.rpt and
# sources/rtl/jet_fcnn/jet_timing.rpt.
#
# By default the script creates jet_top_bd, which contains expandable layer
# and neuron-lane hierarchies.
# Use --no-bd to skip them for a faster synthesis-only build.  Use --bd-top to
# synthesize the jet_top_bd wrapper instead of the plain jet_top RTL.
# Use --no-synth to create and validate the project/block designs without
# launching synthesis.
#
# NOTE: jet_top has a simple start/x_valid/done interface, not an AXI
# interface.  Use --impl only after adding board-specific pin constraints or
# wrapping the design in an AXI peripheral.
#*****************************************************************************************

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set rtl_dir    [file join $repo_root sources rtl jet_fcnn]
set mem_dir    [file join $rtl_dir mem]
set proj_name  ml_pitaya_jet_fcc
set part       xc7z010clg400-1
set top        jet_top

set run_impl 0
set run_bd   1
set bd_top   0
set run_synth 1
if {[info exists ::argv]} {
    foreach option $::argv {
        switch -- $option {
            "--impl"   { set run_impl 1 }
            "--no-bd"  { set run_bd 0 }
            "--bd-top" { set bd_top 1 }
            "--no-synth" { set run_synth 0 }
            "--help" {
                puts "Usage: vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl \[-tclargs --impl | --no-bd | --bd-top | --no-synth\]"
                exit 0
            }
        }
    }
}
if {$bd_top} {
    set run_bd 1
}

puts "INFO: Vivado [version -short]"
puts "INFO: Repository root: $repo_root"
puts "INFO: Jet RTL dir   : $rtl_dir"

# Older versions of the project scripts linked mem/ into the project. Remove
# any such link before create_project -force deletes the project directory.
set old_mem_link [file join $script_dir $proj_name "${proj_name}.runs" synth_1 mem]
set old_type ""
if {![catch {file type $old_mem_link} old_type] && $old_type eq "link"} {
    file delete $old_mem_link
}

create_project $proj_name [file join $script_dir $proj_name] -part $part -force
set proj_dir [get_property directory [current_project]]

set_property include_dirs [list $rtl_dir] [current_fileset]

add_files -norecurse [list \
    [file join $rtl_dir jet_neuron_lane.v] \
    [file join $rtl_dir jet_layer_ctrl.v] \
    [file join $rtl_dir generated jet_layers.v] \
    [file join $rtl_dir jet_sequencer.v] \
    [file join $rtl_dir jet_bd_refs.v] \
    [file join $rtl_dir jet_top.v] \
]

set params_file [file join $rtl_dir jet_params.vh]
add_files -norecurse $params_file
set_property file_type {Verilog Header} [get_files $params_file]

set mem_files [glob -nocomplain [file join $mem_dir *.mem]]
if {[llength $mem_files]} {
    add_files -norecurse $mem_files
    foreach mem_file $mem_files {
        set_property file_type {Memory Initialization Files} [get_files $mem_file]
    }
    puts "INFO: Added [llength $mem_files] memory files from $mem_dir"
} else {
    error "No .mem files found in $mem_dir. Run scripts/11_export_jet_fcnn_rtl.py first."
}

add_files -fileset constrs_1 -norecurse [file join $rtl_dir jet_timing.xdc]

# Teaching block designs. They are generated before the top is fixed so that
# Vivado cannot accidentally leave a BD wrapper as the synthesis top.
if {$run_bd} {
    source [file join $repo_root sources bd jet_block_designs.tcl]
    jet_build_block_designs
}

if {$bd_top} {
    set top jet_top_bd_wrapper
}
set_property top $top [current_fileset]
set_property top_auto_set 0 [current_fileset]

# $readmemh resolves relative to the synthesis run directory. Copy the
# generated memories into the run directory before launching.
set synth_run_dir [file join $proj_dir "${proj_name}.runs" synth_1]
file mkdir $synth_run_dir
file delete -force [file join $synth_run_dir mem]
file mkdir [file join $synth_run_dir mem]
foreach mem_file $mem_files {
    file copy -force $mem_file [file join $synth_run_dir mem]
}

# Copy the memories again if the synthesis run is reset and launched from the
# GUI. A real directory is used instead of a symlink so create_project -force
# can never delete the source mem/ directory.
set pre_hook [file join $proj_dir jet_synth_pre.tcl]
set fh [open $pre_hook w]
puts $fh "# Auto-generated by build_ml_pitaya_jet_fcc.tcl"
puts $fh "set dest \[file join \[pwd\] mem\]"
puts $fh "file mkdir \$dest"
puts $fh "foreach f \[glob -nocomplain \[file join {$mem_dir} *.mem\]\] {"
puts $fh "    file copy -force \$f \$dest"
puts $fh "}"
close $fh
set_property STEPS.SYNTH_DESIGN.TCL.PRE $pre_hook [get_runs synth_1]

if {!$run_synth} {
    puts "INFO: Synthesis skipped (--no-synth)"
    puts "INFO: Project ready: [file join $script_dir $proj_name ${proj_name}.xpr]"
    exit 0
}

launch_runs synth_1 -jobs 8
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    error "Synthesis failed. Check [file join $proj_dir ${proj_name}.runs synth_1 runme.log]"
}
open_run synth_1 -name synth_1
report_utilization -hierarchical -file [file join $rtl_dir jet_utilization.rpt]
report_timing_summary -file [file join $rtl_dir jet_timing.rpt]
puts "INFO: Wrote [file join $rtl_dir jet_utilization.rpt]"
puts "INFO: Wrote [file join $rtl_dir jet_timing.rpt]"

if {$run_impl} {
    puts "WARNING: --impl uses the bare jet_top interface. Add board pin"
    puts "WARNING: constraints or an AXI wrapper before expecting placement to pass."
    launch_runs impl_1 -to_step write_bitstream -jobs 8
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
        error "Implementation failed. Check [file join $proj_dir ${proj_name}.runs impl_1 runme.log]"
    }
    open_run impl_1
    report_utilization -hierarchical -file [file join $rtl_dir jet_impl_utilization.rpt]
    report_timing_summary -file [file join $rtl_dir jet_impl_timing.rpt]
    puts "INFO: Wrote implementation reports to $rtl_dir"
}

puts "INFO: Project ready: [file join $script_dir $proj_name ${proj_name}.xpr]"
