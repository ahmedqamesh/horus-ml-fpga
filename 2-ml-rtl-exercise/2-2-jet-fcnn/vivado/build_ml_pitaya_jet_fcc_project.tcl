#*****************************************************************************************
# build_ml_pitaya_jet_fcc_project.tcl
#
# Recreate the Vivado project for the jet-tagging FCNN implemented with the
# neuron-lane RTL flow.  The project uses the Red Pitaya Zynq-7010 part.
#
# Usage (from the repository root):
#   vivado -mode batch -source 2-ml-rtl-exercise/2-2-jet-fcnn/vivado/build_ml_pitaya_jet_fcc_project.tcl
#
# Optional:
#   vivado -mode batch -source 2-ml-rtl-exercise/2-2-jet-fcnn/vivado/build_ml_pitaya_jet_fcc_project.tcl -tclargs --no-bd
#   vivado -mode batch -source 2-ml-rtl-exercise/2-2-jet-fcnn/vivado/build_ml_pitaya_jet_fcc_project.tcl -tclargs --rtl-top
#
# The project is created in 2-ml-rtl-exercise/2-2-jet-fcnn/vivado/ml_pitaya_jet_fcc.
#
# By default the script creates the PS-controlled jet_top_bd.  The block
# design contains the Zynq processing system, an AXI SmartConnect, AXI GPIO
# control/status registers, and the expandable layer/neuron-lane hierarchies.
# The synthesized top is jet_top_bd_wrapper, which exposes only DDR and
# FIXED_IO.  The FCNN is controlled by software running on the PS through the
# AXI GPIO register map.
#
# Use --no-bd to skip the block design and use the plain-RTL jet_top.  Use
# --rtl-top to create the block design but keep the plain-RTL top.  Run
# test/build_project.tcl to synthesize and implement the generated project.
#*****************************************************************************************

set script_dir [file dirname [file normalize [info script]]]
set exercise_dir [file normalize [file join $script_dir ..]]
set repo_root  [file normalize [file join $script_dir ../../..]]
set rtl_dir    [file join $exercise_dir sources]
set glue_dir [file join $script_dir ../sources]
set mem_dir    [file join $rtl_dir mem]
set project_dir [file join $exercise_dir vivado ml_pitaya_jet_fcc]
set proj_name  ml_pitaya_jet_fcc
set part       xc7z010clg400-1
set top        jet_top
file mkdir [file dirname $project_dir]

if {[info exists ::env(HOME)]} {
    file mkdir [file join $::env(HOME) .Xilinx Vivado tclapp]
}

set run_bd   1
set bd_top   1
if {[info exists ::argv]} {
    foreach option $::argv {
        switch -- $option {
            "--no-bd"  { set run_bd 0 }
            "--bd-top" { set bd_top 1 }
            "--rtl-top" { set bd_top 0 }
            "--help" {
                puts "Usage: vivado -mode batch -source 2-ml-rtl-exercise/2-2-jet-fcnn/vivado/build_ml_pitaya_jet_fcc_project.tcl \[-tclargs --no-bd | --bd-top | --rtl-top\]"
                exit 0
            }
        }
    }
}
if {$bd_top} {
    set run_bd 1
}
if {!$run_bd} {
    set bd_top 0
}

puts "INFO: Vivado [version -short]"
puts "INFO: Repository root: $repo_root"
puts "INFO: Jet RTL dir   : $rtl_dir"

# Older versions of the project scripts linked mem/ into the project. Remove
# any such link before create_project -force deletes the project directory.
set old_mem_link [file join $project_dir "${proj_name}.runs" synth_1 mem]
set old_type ""
if {![catch {file type $old_mem_link} old_type] && $old_type eq "link"} {
    file delete $old_mem_link
}

create_project $proj_name $project_dir -part $part -force
set proj_dir [get_property directory [current_project]]

set_property include_dirs [list $rtl_dir] [current_fileset]

add_files -norecurse [list \
    [file join $rtl_dir jet_neuron_lane.v] \
    [file join $rtl_dir jet_layer_ctrl.v] \
    [file join $rtl_dir generated jet_layers.v] \
    [file join $rtl_dir jet_sequencer.v] \
    [file join $rtl_dir jet_bd_refs.v] \
    [file join $rtl_dir jet_top.v] \
    [file join $glue_dir axi_gpio_glue.v] \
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

# Timing constraint for the standalone RTL top.  The PS block design gets its
# 100 MHz clock from FCLK_CLK0, and the top-level wrapper has no "clk" port.
if {!$bd_top} {
    add_files -fileset constrs_1 -norecurse [file join $rtl_dir jet_timing.xdc]
}

# Teaching block designs. They are generated before the top is fixed so that
# Vivado cannot accidentally leave a BD wrapper as the synthesis top.
if {$run_bd} {
    source [file join $rtl_dir bd jet_block_designs.tcl]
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
puts $fh "# Auto-generated by build_ml_pitaya_jet_fcc_project.tcl"
puts $fh "set dest \[file join \[pwd\] mem\]"
puts $fh "file mkdir \$dest"
puts $fh "foreach f \[glob -nocomplain \[file join {$mem_dir} *.mem\]\] {"
puts $fh "    file copy -force \$f \$dest"
puts $fh "}"
close $fh
set_property STEPS.SYNTH_DESIGN.TCL.PRE $pre_hook [get_runs synth_1]

puts "INFO: Project created: [file join $project_dir ${proj_name}.xpr]"
close_project
