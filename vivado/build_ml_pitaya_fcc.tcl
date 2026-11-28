#*****************************************************************************************
# build_ml_pitaya_fcc.tcl
#
# Build a persistent Vivado project for the MNIST fully connected network
# (FCNN).  The project uses the Red Pitaya Zynq-7010 part and the
# hand-written neuron/layer/sequencer sources in sources/rtl/fcnn.  By default
# the design is wrapped in a PS-controlled block design so software can load
# inputs and read logits over AXI-Lite.
#
# Usage (from the repository root):
#   vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl
#
# Optional:
#   vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl -tclargs --impl
#   vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl -tclargs --no-bd
#   vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl -tclargs --rtl-top
#   vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl -tclargs --no-synth
#
# The project is created in vivado/ml_pitaya_fcc.  Synthesis reports are
# written to sources/rtl/fcnn/fcnn_utilization.rpt and
# sources/rtl/fcnn/fcnn_timing.rpt.
#
# By default the script creates the PS-controlled fcnn_top_bd.  The block
# design contains the Zynq processing system, an AXI SmartConnect, AXI GPIO
# control/status registers, and the expandable layer/neuron hierarchies.  The
# synthesized top is fcnn_top_bd_wrapper, which exposes only DDR and FIXED_IO.
# The FCNN is controlled by software running on the PS through the AXI GPIO
# register map.
#
# Use --no-bd to skip the block design and synthesize the plain-RTL fcnn_top
# for a standalone resource report.  Use --rtl-top to create the block design
# but keep the plain-RTL top.  Use --no-synth to create and validate the
# project/block design without launching synthesis.
#
# NOTE: with the default PS-controlled block design, --impl can generate a
# bitstream without adding board-specific FCNN pin constraints.  The plain-RTL
# top still needs pin constraints before implementation.
#*****************************************************************************************

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set rtl_dir    [file join $repo_root sources rtl fcnn]
set mem_dir    [file join $rtl_dir mem]
set proj_name  ml_pitaya_fcc
set part       xc7z010clg400-1
set top        fcnn_top

if {[info exists ::env(HOME)]} {
    file mkdir [file join $::env(HOME) .Xilinx Vivado tclapp]
}

# Optional implementation run and block-design generation.
set run_impl 0
set run_bd   1
set bd_top   1
set run_synth 1
if {[info exists ::argv]} {
    foreach option $::argv {
        switch -- $option {
            "--impl"  { set run_impl 1 }
            "--no-bd" { set run_bd 0 }
            "--bd-top" { set bd_top 1 }
            "--rtl-top" { set bd_top 0 }
            "--no-synth" { set run_synth 0 }
            "--help" {
                puts "Usage: vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl \[-tclargs --impl | --no-bd | --bd-top | --rtl-top | --no-synth\]"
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
puts "INFO: FCNN RTL dir   : $rtl_dir"

# Older versions of this script linked mem/ into the project. Remove any such
# link before create_project -force deletes the project directory, because
# following the link would otherwise delete the source memory files.
set old_mem_link [file join $script_dir $proj_name "${proj_name}.runs" synth_1 mem]
set old_type ""
if {![catch {file type $old_mem_link} old_type] && $old_type eq "link"} {
    file delete $old_mem_link
}

# Create the project (overwrite an existing one).
create_project $proj_name [file join $script_dir $proj_name] -part $part -force
set proj_dir [get_property directory [current_project]]

# Include search path for fcnn_params.vh.
set_property include_dirs [list $rtl_dir] [current_fileset]

# RTL sources.
add_files -norecurse [list \
    [file join $rtl_dir fcnn_neuron.v] \
    [file join $rtl_dir generated fcnn_layers.v] \
    [file join $rtl_dir fcnn_sequencer.v] \
    [file join $rtl_dir fcnn_bd_refs.v] \
    [file join $rtl_dir fcnn_top.v] \
    [file join $repo_root sources rtl common axi_gpio_glue.v] \
]

# Parameter header.
set params_file [file join $rtl_dir fcnn_params.vh]
add_files -norecurse $params_file
set_property file_type {Verilog Header} [get_files $params_file]

# Per-neuron weight and bias memories. They are added to the project for
# visibility; the actual $readmemh path is resolved through the "mem" copy
# created in the synthesis run directory below.
set mem_files [glob -nocomplain [file join $mem_dir *.mem]]
if {[llength $mem_files] > 0} {
    add_files -norecurse $mem_files
    foreach mem_file $mem_files {
        set_property file_type {Memory Initialization Files} [get_files $mem_file]
    }
    puts "INFO: Added [llength $mem_files] memory files from $mem_dir"
} else {
    error "No .mem files found in $mem_dir. Run scripts/8_export_fcnn_rtl.py first."
}

# Timing constraint for the standalone RTL top.  The PS block design gets its
# 100 MHz clock from FCLK_CLK0, and the top-level wrapper has no "clk" port.
if {!$bd_top} {
    add_files -fileset constrs_1 -norecurse [file join $rtl_dir fcnn_timing.xdc]
}

# Teaching block designs.  They are generated before the top is fixed so that
# Vivado cannot accidentally leave a BD wrapper as the synthesis top.
if {$run_bd} {
    source [file join $repo_root sources bd fcc_block_designs.tcl]
    fcnn_build_block_designs
}

# Top-level module.
if {$bd_top} {
    set top fcnn_top_bd_wrapper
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
# GUI or from another script. A real directory is used instead of a symlink so
# that `create_project -force` can never delete the source mem/ directory.
set pre_hook [file join $proj_dir fcnn_synth_pre.tcl]
set fh [open $pre_hook w]
puts $fh "# Auto-generated by build_ml_pitaya_fcc.tcl"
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

# Synthesize.
reset_run synth_1
launch_runs synth_1 -jobs 1
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    error "Synthesis failed. Check [file join $proj_dir ${proj_name}.runs synth_1 runme.log]"
}
open_run synth_1 -name synth_1
report_utilization -hierarchical -file [file join $rtl_dir fcnn_utilization.rpt]
report_timing_summary -file [file join $rtl_dir fcnn_timing.rpt]
puts "INFO: Wrote [file join $rtl_dir fcnn_utilization.rpt]"
puts "INFO: Wrote [file join $rtl_dir fcnn_timing.rpt]"

# Optional implementation and bitstream.
if {$run_impl} {
    if {!$bd_top} {
        puts "WARNING: --impl uses the bare fcnn_top interface, which has no"
        puts "WARNING: board pin constraints. Use the default PS-controlled"
        puts "WARNING: block design or add board-specific pin constraints."
    }
    reset_run impl_1
    launch_runs impl_1 -to_step write_bitstream -jobs 1
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
        error "Implementation failed. Check [file join $proj_dir ${proj_name}.runs impl_1 runme.log]"
    }
    open_run impl_1
    report_utilization -hierarchical -file [file join $rtl_dir fcnn_impl_utilization.rpt]
    report_timing_summary -file [file join $rtl_dir fcnn_impl_timing.rpt]
    puts "INFO: Wrote implementation reports to $rtl_dir"
}

puts "INFO: Project ready: [file join $script_dir $proj_name ${proj_name}.xpr]"
