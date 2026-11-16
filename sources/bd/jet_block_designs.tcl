#*****************************************************************************************
# jet_block_designs.tcl
#
# Create teaching-oriented IP Integrator block designs for the jet-tagging FCNN:
#
#   jet_top_bd     - jet_sequencer + four expandable layer hierarchies
#
# This script is used only by build_ml_pitaya_jet_fcc.tcl.  The MNIST block
# designs live in fcc_block_designs.tcl and are used only by
# build_ml_pitaya_fcc.tcl.
#
# The designs are for visualization and hierarchy exploration.  The normal
# synthesis flow still uses the plain-RTL jet_top unless --bd-top is passed to
# build_ml_pitaya_jet_fcc.tcl.
#
# This file is normally sourced after the RTL has been added to the project. It
# can also be sourced manually from an open project:
#
#   source sources/bd/jet_block_designs.tcl
#   jet_build_block_designs
#*****************************************************************************************

proc jet_bd_port {name direction width} {
    if {$name eq "clk"} {
        create_bd_port -dir I -type clk -freq_hz 100000000 clk
    } elseif {$name eq "rst"} {
        create_bd_port -dir I -type rst rst
    } elseif {$width <= 1} {
        create_bd_port -dir $direction $name
    } else {
        create_bd_port -dir $direction -from [expr {$width - 1}] -to 0 $name
    }
}

proc jet_bd_hier_pin {name direction width} {
    if {$name eq "clk"} {
        create_bd_pin -dir I -type clk clk
    } elseif {$name eq "rst"} {
        create_bd_pin -dir I -type rst rst
    } elseif {$width <= 1} {
        create_bd_pin -dir $direction $name
    } else {
        create_bd_pin -dir $direction -from [expr {$width - 1}] -to 0 $name
    }
}

proc jet_finalize_bd {bd_name} {
    regenerate_bd_layout
    validate_bd_design -force
    save_bd_design

    set bd_file [get_files ${bd_name}.bd]
    generate_target all $bd_file

    set wrapper_files [make_wrapper -files $bd_file -top]
    if {[llength [get_files -quiet ${bd_name}_wrapper.v]] == 0} {
        foreach wrapper_file $wrapper_files {
            add_files -norecurse $wrapper_file
        }
    }

    puts "INFO: Created block design $bd_name"
}

proc jet_add_layer_hierarchy {
    cell_name layer_number num_inputs num_outputs num_lanes outputs_per_lane
    sel_width data_width acc_width frac_bits relu
} {
    set parent_instance [current_bd_instance]
    set hier_cell [create_bd_cell -type hier $cell_name]
    current_bd_instance $hier_cell

    set input_width [expr {$num_inputs * $data_width}]
    set output_width [expr {$num_outputs * $data_width}]
    set neuron_index_width 6
    set lane_index_width [expr {$outputs_per_lane * $neuron_index_width}]

    jet_bd_hier_pin clk I 1
    jet_bd_hier_pin rst I 1
    jet_bd_hier_pin start I 1
    jet_bd_hier_pin x_in I $input_width
    jet_bd_hier_pin y_out O $output_width
    jet_bd_hier_pin done O 1
    jet_bd_hier_pin busy O 1

    set ctrl [create_bd_cell -type module -reference jet_layer_ctrl_bd ctrl_0]
    set_property -dict [list \
        CONFIG.NUM_INPUTS $num_inputs \
        CONFIG.NUM_OUTPUTS $num_outputs \
        CONFIG.NUM_LANES $num_lanes \
        CONFIG.OUTPUTS_PER_LANE $outputs_per_lane \
        CONFIG.SEL_WIDTH $sel_width \
        CONFIG.DW $data_width \
    ] $ctrl

    set lane_data_concat [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 lane_data_concat]
    set_property -dict [list CONFIG.NUM_PORTS $num_lanes] $lane_data_concat
    for {set i 0} {$i < $num_lanes} {incr i} {
        set_property -dict [list CONFIG.IN${i}_WIDTH $data_width] $lane_data_concat
    }

    set lane_valid_concat [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 lane_valid_concat]
    set_property -dict [list CONFIG.NUM_PORTS $num_lanes] $lane_valid_concat
    for {set i 0} {$i < $num_lanes} {incr i} {
        set_property -dict [list CONFIG.IN${i}_WIDTH {1}] $lane_valid_concat
    }

    for {set i 0} {$i < $num_lanes} {incr i} {
        set cell_name neuron_lane_$i
        set lane_hier [create_bd_cell -type hier $cell_name]
        set weight_file "mem/jl${layer_number}_lane${i}_w.mem"
        set bias_file "mem/jl${layer_number}_lane${i}_b.mem"
        current_bd_instance $lane_hier

        jet_bd_hier_pin clk I 1
        jet_bd_hier_pin rst I 1
        jet_bd_hier_pin clear I 1
        jet_bd_hier_pin neuron_sel I $sel_width
        jet_bd_hier_pin in_data I $data_width
        jet_bd_hier_pin in_valid I 1
        jet_bd_hier_pin out_data O $data_width
        jet_bd_hier_pin out_valid O 1
        jet_bd_hier_pin logical_neuron_indices O $lane_index_width

        set neuron_index_concat [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 neuron_index_concat]
        set_property -dict [list CONFIG.NUM_PORTS $outputs_per_lane] $neuron_index_concat
        for {set neuron 0} {$neuron < $outputs_per_lane} {incr neuron} {
            set_property -dict [list CONFIG.IN${neuron}_WIDTH $neuron_index_width] $neuron_index_concat
        }

        set lane [create_bd_cell -type module -reference jet_neuron_lane_bd neuron_engine]
        set_property -dict [list \
            CONFIG.NUM_INPUTS $num_inputs \
            CONFIG.OUTPUTS_PER_LANE $outputs_per_lane \
            CONFIG.SEL_WIDTH $sel_width \
            CONFIG.DW $data_width \
            CONFIG.ACC_WIDTH $acc_width \
            CONFIG.FRAC_BITS $frac_bits \
            CONFIG.RELU $relu \
            CONFIG.WEIGHT_FILE $weight_file \
            CONFIG.BIAS_FILE $bias_file \
        ] $lane

        for {set neuron 0} {$neuron < $outputs_per_lane} {incr neuron} {
            set logical_index [expr {$i + $neuron * $num_lanes}]
            set marker [create_bd_cell -type module -reference jet_logical_neuron neuron_$neuron]
            set_property -dict [list \
                CONFIG.LOGICAL_NEURON_INDEX $logical_index \
                CONFIG.INDEX_WIDTH $neuron_index_width \
            ] $marker
            connect_bd_net [get_bd_pins $marker/neuron_index] \
                [get_bd_pins neuron_index_concat/In$neuron]
        }
        connect_bd_net [get_bd_pins neuron_index_concat/dout] \
            [get_bd_pins logical_neuron_indices]

        foreach port {clk rst clear neuron_sel in_data in_valid} {
            connect_bd_net [get_bd_pins $port] [get_bd_pins neuron_engine/$port]
        }
        foreach port {out_data out_valid} {
            connect_bd_net [get_bd_pins neuron_engine/$port] [get_bd_pins $port]
        }
        current_bd_instance $hier_cell

        connect_bd_net [get_bd_pins clk] [get_bd_pins $cell_name/clk]
        connect_bd_net [get_bd_pins rst] [get_bd_pins $cell_name/rst]
        connect_bd_net [get_bd_pins ctrl_0/lane_clear] [get_bd_pins $cell_name/clear]
        connect_bd_net [get_bd_pins ctrl_0/lane_sel] [get_bd_pins $cell_name/neuron_sel]
        connect_bd_net [get_bd_pins ctrl_0/lane_in_valid] [get_bd_pins $cell_name/in_valid]
        connect_bd_net [get_bd_pins ctrl_0/lane_in_data] [get_bd_pins $cell_name/in_data]
        connect_bd_net [get_bd_pins $cell_name/out_data] [get_bd_pins lane_data_concat/In$i]
        connect_bd_net [get_bd_pins $cell_name/out_valid] [get_bd_pins lane_valid_concat/In$i]
    }

    connect_bd_net [get_bd_pins lane_data_concat/dout] [get_bd_pins ctrl_0/lane_out]
    connect_bd_net [get_bd_pins lane_valid_concat/dout] [get_bd_pins ctrl_0/lane_out_valid]
    foreach port {clk rst start x_in} {
        connect_bd_net [get_bd_pins $port] [get_bd_pins ctrl_0/$port]
    }
    foreach port {y_out done busy} {
        connect_bd_net [get_bd_pins ctrl_0/$port] [get_bd_pins $port]
    }

    current_bd_instance $parent_instance
}

proc jet_create_top_bd {} {
    set bd_name jet_top_bd
    if {[llength [get_files -quiet ${bd_name}.bd]] != 0} {
        puts "INFO: Block design $bd_name already exists, skipping"
        return
    }

    create_bd_design $bd_name

    jet_bd_port clk I 1
    jet_bd_port rst I 1
    jet_bd_port start I 1
    jet_bd_port x_in I 16
    jet_bd_port x_valid I 1
    jet_bd_port logits O 80
    jet_bd_port done O 1
    jet_bd_port busy O 1

    set sequencer [create_bd_cell -type module -reference jet_sequencer sequencer_0]
    set_property -dict [list \
        CONFIG.DW 16 \
        CONFIG.L1_IN 16 \
        CONFIG.L1_OUT 64 \
        CONFIG.L2_OUT 32 \
        CONFIG.L3_OUT 32 \
        CONFIG.L4_OUT 5 \
    ] $sequencer
    jet_add_layer_hierarchy layer1_0 1 16 64 16 4 2 16 48 9 1
    jet_add_layer_hierarchy layer2_0 2 64 32 16 2 1 16 48 9 1
    jet_add_layer_hierarchy layer3_0 3 32 32 16 2 1 16 48 9 1
    jet_add_layer_hierarchy layer4_0 4 32 5 5 1 1 16 48 9 0

    connect_bd_net [get_bd_ports clk] [get_bd_pins sequencer_0/clk]
    connect_bd_net [get_bd_ports rst] [get_bd_pins sequencer_0/rst]
    foreach cell {layer1_0 layer2_0 layer3_0 layer4_0} {
        connect_bd_net [get_bd_ports clk] [get_bd_pins $cell/clk]
        connect_bd_net [get_bd_ports rst] [get_bd_pins $cell/rst]
    }

    connect_bd_net [get_bd_ports start]   [get_bd_pins sequencer_0/start]
    connect_bd_net [get_bd_ports x_in]    [get_bd_pins sequencer_0/x_in]
    connect_bd_net [get_bd_ports x_valid] [get_bd_pins sequencer_0/x_valid]
    connect_bd_net [get_bd_ports logits]  [get_bd_pins sequencer_0/logits]
    connect_bd_net [get_bd_ports done]    [get_bd_pins sequencer_0/done]
    connect_bd_net [get_bd_ports busy]    [get_bd_pins sequencer_0/busy]

    connect_bd_net [get_bd_pins sequencer_0/l1_start] [get_bd_pins layer1_0/start]
    connect_bd_net [get_bd_pins sequencer_0/x_buf]    [get_bd_pins layer1_0/x_in]
    connect_bd_net [get_bd_pins layer1_0/y_out]       [get_bd_pins sequencer_0/y1_flat]
    connect_bd_net [get_bd_pins layer1_0/done]        [get_bd_pins sequencer_0/y1_done]

    connect_bd_net [get_bd_pins sequencer_0/l2_start] [get_bd_pins layer2_0/start]
    connect_bd_net [get_bd_pins sequencer_0/y1_buf]   [get_bd_pins layer2_0/x_in]
    connect_bd_net [get_bd_pins layer2_0/y_out]       [get_bd_pins sequencer_0/y2_flat]
    connect_bd_net [get_bd_pins layer2_0/done]        [get_bd_pins sequencer_0/y2_done]

    connect_bd_net [get_bd_pins sequencer_0/l3_start] [get_bd_pins layer3_0/start]
    connect_bd_net [get_bd_pins sequencer_0/y2_buf]   [get_bd_pins layer3_0/x_in]
    connect_bd_net [get_bd_pins layer3_0/y_out]       [get_bd_pins sequencer_0/y3_flat]
    connect_bd_net [get_bd_pins layer3_0/done]        [get_bd_pins sequencer_0/y3_done]

    connect_bd_net [get_bd_pins sequencer_0/l4_start] [get_bd_pins layer4_0/start]
    connect_bd_net [get_bd_pins sequencer_0/y3_buf]   [get_bd_pins layer4_0/x_in]
    connect_bd_net [get_bd_pins layer4_0/y_out]       [get_bd_pins sequencer_0/y4_flat]
    connect_bd_net [get_bd_pins layer4_0/done]        [get_bd_pins sequencer_0/y4_done]

    jet_finalize_bd $bd_name
}

proc jet_build_block_designs {} {
    update_compile_order -fileset sources_1

    jet_create_top_bd

    update_compile_order -fileset sources_1
    puts "INFO: Jet top block design is ready"
}
