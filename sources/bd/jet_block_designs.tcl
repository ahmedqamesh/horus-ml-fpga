#*****************************************************************************************
# jet_block_designs.tcl
#
# Create the PS-controlled IP Integrator block design for the jet-tagging FCNN:
#
#   jet_top_bd      - Zynq PS + AXI interconnect + AXI GPIO control/status +
#                     jet_sequencer and four expandable layer hierarchies
#
# The FCNN is controlled from the processing system over AXI-Lite.  The block
# design exposes only the Zynq DDR and FIXED_IO interfaces; the FCNN
# start/x_valid/logits pins stay inside the block design.
#
# This script is used only by build_ml_pitaya_jet_fcc.tcl.  The MNIST block
# design lives in fcc_block_designs.tcl and is used only by
# build_ml_pitaya_fcc.tcl.
#
# This file is normally sourced after the RTL has been added to the project. It
# can also be sourced manually from an open project:
#
#   source sources/bd/jet_block_designs.tcl
#   jet_build_block_designs
#*****************************************************************************************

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
    set parent_instance [current_bd_instance .]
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

proc jet_create_core {} {
    set parent_instance [current_bd_instance .]
    set core [create_bd_cell -type hier jet_core]
    current_bd_instance $core

    jet_bd_hier_pin clk I 1
    jet_bd_hier_pin rst I 1
    jet_bd_hier_pin start I 1
    jet_bd_hier_pin x_in I 16
    jet_bd_hier_pin x_valid I 1
    jet_bd_hier_pin logits O 80
    jet_bd_hier_pin done O 1
    jet_bd_hier_pin busy O 1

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

    connect_bd_net [get_bd_pins clk] [get_bd_pins sequencer_0/clk]
    connect_bd_net [get_bd_pins rst] [get_bd_pins sequencer_0/rst]
    foreach cell {layer1_0 layer2_0 layer3_0 layer4_0} {
        connect_bd_net [get_bd_pins clk] [get_bd_pins $cell/clk]
        connect_bd_net [get_bd_pins rst] [get_bd_pins $cell/rst]
    }

    connect_bd_net [get_bd_pins start]   [get_bd_pins sequencer_0/start]
    connect_bd_net [get_bd_pins x_in]    [get_bd_pins sequencer_0/x_in]
    connect_bd_net [get_bd_pins x_valid] [get_bd_pins sequencer_0/x_valid]
    connect_bd_net [get_bd_pins logits]  [get_bd_pins sequencer_0/logits]
    connect_bd_net [get_bd_pins done]    [get_bd_pins sequencer_0/done]
    connect_bd_net [get_bd_pins busy]    [get_bd_pins sequencer_0/busy]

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

    current_bd_instance $parent_instance
}

proc jet_create_top_bd {} {
    set bd_name jet_top_bd
    if {[llength [get_files -quiet ${bd_name}.bd]] != 0} {
        puts "INFO: Block design $bd_name already exists, skipping"
        return
    }

    create_bd_design $bd_name

    create_bd_intf_port -mode Master -vlnv xilinx.com:interface:ddrx_rtl:1.0 DDR
    create_bd_intf_port -mode Master -vlnv xilinx.com:display_processing_system7:fixedio_rtl:1.0 FIXED_IO

    set ps [create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7:5.5 processing_system7_0]
    set_property -dict [list \
        CONFIG.PCW_FPGA_FCLK0_ENABLE {1} \
        CONFIG.PCW_FPGA0_PERIPHERAL_FREQMHZ {100} \
        CONFIG.PCW_USE_M_AXI_GP0 {1} \
    ] $ps

    set sys_rst [create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_ps7_0_100M]
    set smc [create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 axi_smc]
    set_property -dict [list CONFIG.NUM_MI {5} CONFIG.NUM_SI {1}] $smc

    set ctrl_gpio [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_ctrl]
    set_property -dict [list CONFIG.C_ALL_OUTPUTS {1} CONFIG.C_GPIO_WIDTH {32}] $ctrl_gpio

    set status_gpio [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_status]
    set_property -dict [list CONFIG.C_ALL_INPUTS {1} CONFIG.C_GPIO_WIDTH {32}] $status_gpio

    set logit_widths {32 32 16}
    for {set i 0} {$i < 3} {incr i} {
        set width [lindex $logit_widths $i]
        set gpio [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_logits_$i]
        set_property -dict [list CONFIG.C_ALL_INPUTS {1} CONFIG.C_GPIO_WIDTH $width] $gpio
    }

    jet_create_core

    set glue [create_bd_cell -type module -reference axi_gpio_glue axi_gpio_glue_0]
    set_property -dict [list CONFIG.DW {16}] $glue

    connect_bd_intf_net -intf_net ps_ddr [get_bd_intf_pins processing_system7_0/DDR] [get_bd_intf_ports DDR]
    connect_bd_intf_net -intf_net ps_fixed_io [get_bd_intf_pins processing_system7_0/FIXED_IO] [get_bd_intf_ports FIXED_IO]
    connect_bd_intf_net -intf_net ps_gp0 [get_bd_intf_pins processing_system7_0/M_AXI_GP0] [get_bd_intf_pins axi_smc/S00_AXI]
    connect_bd_intf_net -intf_net smc_ctrl [get_bd_intf_pins axi_smc/M00_AXI] [get_bd_intf_pins axi_gpio_ctrl/S_AXI]
    connect_bd_intf_net -intf_net smc_status [get_bd_intf_pins axi_smc/M01_AXI] [get_bd_intf_pins axi_gpio_status/S_AXI]
    for {set i 0} {$i < 3} {incr i} {
        set mi [format "M%02d_AXI" [expr {$i + 2}]]
        connect_bd_intf_net -intf_net smc_logits_$i \
            [get_bd_intf_pins axi_smc/$mi] \
            [get_bd_intf_pins axi_gpio_logits_$i/S_AXI]
    }

    connect_bd_net [get_bd_pins processing_system7_0/FCLK_CLK0] \
        [get_bd_pins processing_system7_0/M_AXI_GP0_ACLK] \
        [get_bd_pins rst_ps7_0_100M/slowest_sync_clk] \
        [get_bd_pins axi_smc/aclk] \
        [get_bd_pins axi_gpio_ctrl/s_axi_aclk] \
        [get_bd_pins axi_gpio_status/s_axi_aclk] \
        [get_bd_pins jet_core/clk] \
        [get_bd_pins axi_gpio_glue_0/clk]
    for {set i 0} {$i < 3} {incr i} {
        connect_bd_net [get_bd_pins processing_system7_0/FCLK_CLK0] \
            [get_bd_pins axi_gpio_logits_$i/s_axi_aclk]
    }

    connect_bd_net [get_bd_pins processing_system7_0/FCLK_RESET0_N] \
        [get_bd_pins rst_ps7_0_100M/ext_reset_in]

    connect_bd_net [get_bd_pins rst_ps7_0_100M/peripheral_aresetn] \
        [get_bd_pins axi_smc/aresetn] \
        [get_bd_pins axi_gpio_ctrl/s_axi_aresetn] \
        [get_bd_pins axi_gpio_status/s_axi_aresetn]
    for {set i 0} {$i < 3} {incr i} {
        connect_bd_net [get_bd_pins rst_ps7_0_100M/peripheral_aresetn] \
            [get_bd_pins axi_gpio_logits_$i/s_axi_aresetn]
    }

    connect_bd_net [get_bd_pins rst_ps7_0_100M/peripheral_reset] \
        [get_bd_pins jet_core/rst] \
        [get_bd_pins axi_gpio_glue_0/rst]

    connect_bd_net [get_bd_pins axi_gpio_ctrl/gpio_io_o] [get_bd_pins axi_gpio_glue_0/ctrl_i]
    connect_bd_net [get_bd_pins jet_core/done] [get_bd_pins axi_gpio_glue_0/done]
    connect_bd_net [get_bd_pins jet_core/busy] [get_bd_pins axi_gpio_glue_0/busy]
    connect_bd_net [get_bd_pins axi_gpio_glue_0/status_o] [get_bd_pins axi_gpio_status/gpio_io_i]
    connect_bd_net [get_bd_pins axi_gpio_glue_0/x_out] [get_bd_pins jet_core/x_in]
    connect_bd_net [get_bd_pins axi_gpio_glue_0/x_valid] [get_bd_pins jet_core/x_valid]
    connect_bd_net [get_bd_pins axi_gpio_glue_0/start] [get_bd_pins jet_core/start]

    for {set i 0} {$i < 3} {incr i} {
        set low [expr {$i * 32}]
        set high [expr {($low + 31) < 79 ? ($low + 31) : 79}]
        set slice [create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 logits_slice_$i]
        set_property -dict [list \
            CONFIG.DIN_WIDTH {80} \
            CONFIG.DIN_FROM $high \
            CONFIG.DIN_TO $low \
        ] $slice
        connect_bd_net [get_bd_pins jet_core/logits] [get_bd_pins logits_slice_$i/Din]
        connect_bd_net [get_bd_pins logits_slice_$i/Dout] [get_bd_pins axi_gpio_logits_$i/gpio_io_i]
    }

    assign_bd_address -offset 0x40000000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs axi_gpio_ctrl/S_AXI/Reg] -force
    assign_bd_address -offset 0x40010000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs axi_gpio_status/S_AXI/Reg] -force
    for {set i 0} {$i < 3} {incr i} {
        set offset [expr {0x40020000 + $i * 0x10000}]
        assign_bd_address -offset $offset -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs axi_gpio_logits_$i/S_AXI/Reg] -force
    }

    jet_finalize_bd $bd_name
}

proc jet_build_block_designs {} {
    update_compile_order -fileset sources_1

    jet_create_top_bd

    update_compile_order -fileset sources_1
    puts "INFO: Jet PS-controlled top block design is ready"
}
