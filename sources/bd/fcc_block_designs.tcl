#*****************************************************************************************
# fcc_block_designs.tcl
#
# Create teaching-oriented IP Integrator block designs for the MNIST FCNN:
#
#   fcnn_top_bd     - fcnn_sequencer + three expandable layers and their neurons
#
# The designs are for visualization and hierarchy exploration.  The normal
# synthesis flow still uses the plain-RTL fcnn_top unless --bd-top is passed to
# build_ml_pitaya_fcc.tcl.
#
# This file is normally sourced by build_ml_pitaya_fcc.tcl after the RTL has
# been added to the project.  It can also be sourced manually from an open
# project:
#
#   source sources/bd/fcc_block_designs.tcl
#   fcnn_build_block_designs
#*****************************************************************************************

proc fcnn_bd_port {name direction width} {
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

proc fcnn_finalize_bd {bd_name} {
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

proc fcnn_bd_hier_pin {name direction width} {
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

proc fcnn_add_layer_hierarchy {
    cell_name layer_number num_inputs num_neurons data_width acc_width frac_bits relu
} {
    set parent_instance [current_bd_instance]
    set layer_hier [create_bd_cell -type hier $cell_name]
    current_bd_instance $layer_hier

    fcnn_bd_hier_pin clk I 1
    fcnn_bd_hier_pin rst I 1
    fcnn_bd_hier_pin clear I 1
    fcnn_bd_hier_pin x_in I $data_width
    fcnn_bd_hier_pin x_valid I 1
    fcnn_bd_hier_pin y_out O [expr {$num_neurons * $data_width}]
    fcnn_bd_hier_pin y_valid O 1

    set data_concat [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 data_concat]
    set_property -dict [list CONFIG.NUM_PORTS $num_neurons] $data_concat
    for {set i 0} {$i < $num_neurons} {incr i} {
        set_property -dict [list CONFIG.IN${i}_WIDTH $data_width] $data_concat
    }

    set valid_concat [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 valid_concat]
    set_property -dict [list CONFIG.NUM_PORTS $num_neurons] $valid_concat
    for {set i 0} {$i < $num_neurons} {incr i} {
        set_property -dict [list CONFIG.IN${i}_WIDTH {1}] $valid_concat
    }

    set valid_and [create_bd_cell -type ip -vlnv xilinx.com:ip:util_reduced_logic:2.0 valid_and]
    set_property -dict [list CONFIG.C_OPERATION {and} CONFIG.C_SIZE $num_neurons] $valid_and

    for {set i 0} {$i < $num_neurons} {incr i} {
        set neuron_name neuron_$i
        set neuron [create_bd_cell -type module -reference fcnn_neuron_bd $neuron_name]
        set_property -dict [list \
            CONFIG.NUM_INPUTS $num_inputs \
            CONFIG.IN_WIDTH $data_width \
            CONFIG.W_WIDTH $data_width \
            CONFIG.ACC_WIDTH $acc_width \
            CONFIG.OUT_WIDTH $data_width \
            CONFIG.FRAC_BITS $frac_bits \
            CONFIG.RELU $relu \
            CONFIG.WEIGHT_FILE "mem/w${layer_number}_${i}.mem" \
            CONFIG.BIAS_FILE "mem/b${layer_number}_${i}.mem" \
        ] $neuron

        foreach port {clk rst clear} {
            connect_bd_net [get_bd_pins $port] [get_bd_pins $neuron_name/$port]
        }
        connect_bd_net [get_bd_pins x_in] [get_bd_pins $neuron_name/in_data]
        connect_bd_net [get_bd_pins x_valid] [get_bd_pins $neuron_name/in_valid]
        connect_bd_net [get_bd_pins $neuron_name/out_data] [get_bd_pins data_concat/In$i]
        connect_bd_net [get_bd_pins $neuron_name/out_valid] [get_bd_pins valid_concat/In$i]
    }

    connect_bd_net [get_bd_pins data_concat/dout] [get_bd_pins y_out]
    connect_bd_net [get_bd_pins valid_concat/dout] [get_bd_pins valid_and/Op1]
    connect_bd_net [get_bd_pins valid_and/Res] [get_bd_pins y_valid]

    current_bd_instance $parent_instance
}

proc fcnn_create_top_bd {} {
    set bd_name fcnn_top_bd
    if {[llength [get_files -quiet ${bd_name}.bd]] != 0} {
        puts "INFO: Block design $bd_name already exists, skipping"
        return
    }

    create_bd_design $bd_name

    fcnn_bd_port clk I 1
    fcnn_bd_port rst I 1
    fcnn_bd_port start I 1
    fcnn_bd_port x_in I 16
    fcnn_bd_port x_valid I 1
    fcnn_bd_port logits O 160
    fcnn_bd_port done O 1
    fcnn_bd_port busy O 1

    create_bd_cell -type module -reference fcnn_sequencer sequencer_0
    fcnn_add_layer_hierarchy layer1_0 1 784 16 16 48 9 1
    fcnn_add_layer_hierarchy layer2_0 2 16 16 16 48 9 1
    fcnn_add_layer_hierarchy layer3_0 3 16 10 16 48 9 0

    foreach cell {sequencer_0 layer1_0 layer2_0 layer3_0} {
        connect_bd_net [get_bd_ports clk] [get_bd_pins $cell/clk]
        connect_bd_net [get_bd_ports rst] [get_bd_pins $cell/rst]
    }

    connect_bd_net [get_bd_ports start]   [get_bd_pins sequencer_0/start]
    connect_bd_net [get_bd_ports x_in]    [get_bd_pins sequencer_0/x_in]
    connect_bd_net [get_bd_ports x_valid] [get_bd_pins sequencer_0/x_valid]
    connect_bd_net [get_bd_ports logits]  [get_bd_pins sequencer_0/logits]
    connect_bd_net [get_bd_ports done]    [get_bd_pins sequencer_0/done]
    connect_bd_net [get_bd_ports busy]    [get_bd_pins sequencer_0/busy]

    connect_bd_net [get_bd_pins sequencer_0/l1_clear] [get_bd_pins layer1_0/clear]
    connect_bd_net [get_bd_pins sequencer_0/l1_data]  [get_bd_pins layer1_0/x_in]
    connect_bd_net [get_bd_pins sequencer_0/l1_valid] [get_bd_pins layer1_0/x_valid]
    connect_bd_net [get_bd_pins layer1_0/y_out]       [get_bd_pins sequencer_0/y1_flat]
    connect_bd_net [get_bd_pins layer1_0/y_valid]     [get_bd_pins sequencer_0/y1_valid]

    connect_bd_net [get_bd_pins sequencer_0/l2_clear] [get_bd_pins layer2_0/clear]
    connect_bd_net [get_bd_pins sequencer_0/l2_data]  [get_bd_pins layer2_0/x_in]
    connect_bd_net [get_bd_pins sequencer_0/l2_valid] [get_bd_pins layer2_0/x_valid]
    connect_bd_net [get_bd_pins layer2_0/y_out]       [get_bd_pins sequencer_0/y2_flat]
    connect_bd_net [get_bd_pins layer2_0/y_valid]     [get_bd_pins sequencer_0/y2_valid]

    connect_bd_net [get_bd_pins sequencer_0/l3_clear] [get_bd_pins layer3_0/clear]
    connect_bd_net [get_bd_pins sequencer_0/l3_data]  [get_bd_pins layer3_0/x_in]
    connect_bd_net [get_bd_pins sequencer_0/l3_valid] [get_bd_pins layer3_0/x_valid]
    connect_bd_net [get_bd_pins layer3_0/y_out]       [get_bd_pins sequencer_0/y3_flat]
    connect_bd_net [get_bd_pins layer3_0/y_valid]     [get_bd_pins sequencer_0/y3_valid]

    fcnn_finalize_bd $bd_name
}

proc fcnn_build_block_designs {} {
    update_compile_order -fileset sources_1

    fcnn_create_top_bd

    update_compile_order -fileset sources_1
    puts "INFO: MNIST top block design is ready"
}
