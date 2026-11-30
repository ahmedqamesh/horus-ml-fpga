set project_file ""
set jobs 4
set artifact_dir ""
set prefix "build"
set timestamp_bitstream 1

for {set i 0} {$i < [llength $argv]} {incr i} {
    set arg [lindex $argv $i]
    if {[string equal $arg "-project"]} {
        incr i
        set project_file [lindex $argv $i]
    } elseif {[string equal $arg "-jobs"]} {
        incr i
        set jobs [lindex $argv $i]
    } elseif {[string equal $arg "-artifacts"]} {
        incr i
        set artifact_dir [lindex $argv $i]
    } elseif {[string equal $arg "-prefix"]} {
        incr i
        set prefix [lindex $argv $i]
    } elseif {[string equal $arg "-no-timestamp"]} {
        set timestamp_bitstream 0
    } elseif {[string equal $arg "-help"]} {
        puts "Usage: vivado -mode batch -source test/build_project.tcl -tclargs -project <project.xpr> \[-jobs N\] \[-artifacts <dir>\] \[-prefix <name>\] \[-no-timestamp\]"
        exit 0
    } else {
        puts "ERROR: Unknown option: $arg"
        exit 1
    }
}

if {$project_file eq ""} {
    puts "ERROR: No project file specified"
    exit 1
}
if {![file exists $project_file]} {
    puts "ERROR: Project file not found: $project_file"
    exit 1
}
if {![string is integer -strict $jobs] || $jobs < 1} {
    puts "ERROR: Invalid job count: $jobs"
    exit 1
}

set project_file [file normalize $project_file]
puts "Opening project: $project_file"
open_project $project_file

if {[catch {reset_run synth_1} err]} {
    puts "ERROR: reset_run synth_1 failed: $err"
    close_project
    exit 1
}
if {[catch {launch_runs synth_1 -jobs $jobs} err]} {
    puts "ERROR: Synthesis launch failed: $err"
    close_project
    exit 1
}
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    puts "ERROR: Synthesis failed"
    close_project
    exit 1
}

if {$artifact_dir ne ""} {
    file mkdir $artifact_dir
    open_run synth_1
    report_utilization -hierarchical -file [file join $artifact_dir "${prefix}_synth_utilization.rpt"]
    report_timing_summary -file [file join $artifact_dir "${prefix}_synth_timing.rpt"]
    puts "Synthesis reports written to $artifact_dir"
}

if {[catch {reset_run impl_1} err]} {
    puts "ERROR: reset_run impl_1 failed: $err"
    close_project
    exit 1
}
if {[catch {launch_runs impl_1 -jobs $jobs} err]} {
    puts "ERROR: Implementation launch failed: $err"
    close_project
    exit 1
}
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
    puts "ERROR: Implementation failed"
    close_project
    exit 1
}

if {[catch {launch_runs impl_1 -to_step write_bitstream -jobs $jobs} err]} {
    puts "ERROR: Bitstream generation failed: $err"
    close_project
    exit 1
}
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
    puts "ERROR: Bitstream generation did not complete successfully"
    close_project
    exit 1
}

if {$artifact_dir ne ""} {
    open_run impl_1
    report_utilization -hierarchical -file [file join $artifact_dir "${prefix}_impl_utilization.rpt"]
    report_timing_summary -file [file join $artifact_dir "${prefix}_impl_timing.rpt"]
    puts "Implementation reports written to $artifact_dir"
}

set impl_dir [get_property DIRECTORY [get_runs impl_1]]
set top_name [get_property top [get_filesets sources_1]]
set bitstream_file [file join $impl_dir "${top_name}.bit"]
if {![file exists $bitstream_file]} {
    set bitstream_candidates [glob -nocomplain -directory $impl_dir *.bit]
    if {[llength $bitstream_candidates] == 0} {
        puts "ERROR: Could not locate generated bitstream in $impl_dir"
        close_project
        exit 1
    }
    set bitstream_file [lindex [lsort $bitstream_candidates] end]
}

if {$timestamp_bitstream} {
    set timestamp [clock format [clock seconds] -format "%Y%m%d_%H%M%S"]
    set timestamped_bitstream [file join $impl_dir "[file rootname [file tail $bitstream_file]]_${timestamp}.bit"]
    if {[catch {file rename -force $bitstream_file $timestamped_bitstream} err]} {
        puts "ERROR: Could not rename bitstream with timestamp: $err"
        close_project
        exit 1
    }
    set bitstream_file $timestamped_bitstream
    puts "Timestamped bitstream written to: $bitstream_file"
}

if {$artifact_dir ne ""} {
    if {[catch {file copy -force $bitstream_file [file join $artifact_dir "${prefix}.bit"]} err]} {
        puts "ERROR: Could not copy bitstream to $artifact_dir: $err"
        close_project
        exit 1
    }
}

puts "Build completed successfully"
close_project
