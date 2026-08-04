set moduleName dense_latency_ap_fixed_12_10_5_3_0_ap_fixed_14_12_5_3_0_config3_s
set isTopModule 0
set isCombinational 0
set isDatapathOnly 1
set isPipelined 1
set isPipelined_legacy 1
set pipeline_type function
set FunctionProtocol ap_ctrl_hs
set restart_counter_num 0
set isOneStateSeq 0
set ProfileFlag 0
set StallSigGenFlag 0
set isEnableWaveformDebug 1
set hasInterrupt 0
set DLRegFirstOffset 0
set DLRegItemOffset 0
set svuvm_can_support 1
set cdfgNum 9
set C_modelName {dense_latency<ap_fixed<12, 10, 5, 3, 0>, ap_fixed<14, 12, 5, 3, 0>, config3>}
set C_modelType { int 742 }
set ap_memory_interface_dict [dict create]
set C_modelArgList {
	{ conv_i_i_i576_i int 6 regular  }
	{ conv8_i_i_i542_i int 3 regular  }
	{ conv8_i_i_i503_i int 3 regular  }
	{ conv8_i_i_i464_i int 3 regular  }
	{ conv8_i_i_i425_i int 3 regular  }
	{ conv8_i_i_i386_i int 3 regular  }
	{ conv_i_i_i347_i int 5 regular  }
	{ conv8_i_i_i317_i int 7 regular  }
	{ conv8_i_i_i278_i int 6 regular  }
	{ conv8_i_i_i239_i int 3 regular  }
	{ conv8_i_i_i200_i int 3 regular  }
	{ conv8_i_i_i161_i int 3 regular  }
	{ conv8_i_i_i122_i int 3 regular  }
	{ conv8_i_i_i87_i int 3 regular  }
	{ conv8_i_i_i48_i int 12 regular  }
	{ conv8_i_i_i_i int 11 regular  }
}
set hasAXIMCache 0
set l_AXIML2Cache [list]
set AXIMCacheInstDict [dict create]
set C_modelArgMapList {[ 
	{ "Name" : "conv_i_i_i576_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i542_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i503_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i464_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i425_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i386_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv_i_i_i347_i", "interface" : "wire", "bitwidth" : 5, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i317_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i278_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i239_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i200_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i161_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i122_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i87_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i48_i", "interface" : "wire", "bitwidth" : 12, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i_i", "interface" : "wire", "bitwidth" : 11, "direction" : "READONLY"} , 
 	{ "Name" : "ap_return", "interface" : "wire", "bitwidth" : 742} ]}
# RTL Port declarations: 
set portNum 72
set portList { 
	{ ap_clk sc_in sc_logic 1 clock -1 } 
	{ ap_rst sc_in sc_logic 1 reset -1 active_high_sync } 
	{ conv_i_i_i576_i sc_in sc_lv 6 signal 0 } 
	{ conv8_i_i_i542_i sc_in sc_lv 3 signal 1 } 
	{ conv8_i_i_i503_i sc_in sc_lv 3 signal 2 } 
	{ conv8_i_i_i464_i sc_in sc_lv 3 signal 3 } 
	{ conv8_i_i_i425_i sc_in sc_lv 3 signal 4 } 
	{ conv8_i_i_i386_i sc_in sc_lv 3 signal 5 } 
	{ conv_i_i_i347_i sc_in sc_lv 5 signal 6 } 
	{ conv8_i_i_i317_i sc_in sc_lv 7 signal 7 } 
	{ conv8_i_i_i278_i sc_in sc_lv 6 signal 8 } 
	{ conv8_i_i_i239_i sc_in sc_lv 3 signal 9 } 
	{ conv8_i_i_i200_i sc_in sc_lv 3 signal 10 } 
	{ conv8_i_i_i161_i sc_in sc_lv 3 signal 11 } 
	{ conv8_i_i_i122_i sc_in sc_lv 3 signal 12 } 
	{ conv8_i_i_i87_i sc_in sc_lv 3 signal 13 } 
	{ conv8_i_i_i48_i sc_in sc_lv 12 signal 14 } 
	{ conv8_i_i_i_i sc_in sc_lv 11 signal 15 } 
	{ ap_return_0 sc_out sc_lv 14 signal -1 } 
	{ ap_return_1 sc_out sc_lv 14 signal -1 } 
	{ ap_return_2 sc_out sc_lv 14 signal -1 } 
	{ ap_return_3 sc_out sc_lv 14 signal -1 } 
	{ ap_return_4 sc_out sc_lv 14 signal -1 } 
	{ ap_return_5 sc_out sc_lv 14 signal -1 } 
	{ ap_return_6 sc_out sc_lv 14 signal -1 } 
	{ ap_return_7 sc_out sc_lv 14 signal -1 } 
	{ ap_return_8 sc_out sc_lv 14 signal -1 } 
	{ ap_return_9 sc_out sc_lv 14 signal -1 } 
	{ ap_return_10 sc_out sc_lv 14 signal -1 } 
	{ ap_return_11 sc_out sc_lv 14 signal -1 } 
	{ ap_return_12 sc_out sc_lv 14 signal -1 } 
	{ ap_return_13 sc_out sc_lv 14 signal -1 } 
	{ ap_return_14 sc_out sc_lv 14 signal -1 } 
	{ ap_return_15 sc_out sc_lv 14 signal -1 } 
	{ ap_return_16 sc_out sc_lv 14 signal -1 } 
	{ ap_return_17 sc_out sc_lv 14 signal -1 } 
	{ ap_return_18 sc_out sc_lv 14 signal -1 } 
	{ ap_return_19 sc_out sc_lv 14 signal -1 } 
	{ ap_return_20 sc_out sc_lv 14 signal -1 } 
	{ ap_return_21 sc_out sc_lv 14 signal -1 } 
	{ ap_return_22 sc_out sc_lv 14 signal -1 } 
	{ ap_return_23 sc_out sc_lv 14 signal -1 } 
	{ ap_return_24 sc_out sc_lv 14 signal -1 } 
	{ ap_return_25 sc_out sc_lv 14 signal -1 } 
	{ ap_return_26 sc_out sc_lv 14 signal -1 } 
	{ ap_return_27 sc_out sc_lv 14 signal -1 } 
	{ ap_return_28 sc_out sc_lv 14 signal -1 } 
	{ ap_return_29 sc_out sc_lv 14 signal -1 } 
	{ ap_return_30 sc_out sc_lv 14 signal -1 } 
	{ ap_return_31 sc_out sc_lv 14 signal -1 } 
	{ ap_return_32 sc_out sc_lv 14 signal -1 } 
	{ ap_return_33 sc_out sc_lv 14 signal -1 } 
	{ ap_return_34 sc_out sc_lv 14 signal -1 } 
	{ ap_return_35 sc_out sc_lv 14 signal -1 } 
	{ ap_return_36 sc_out sc_lv 14 signal -1 } 
	{ ap_return_37 sc_out sc_lv 14 signal -1 } 
	{ ap_return_38 sc_out sc_lv 14 signal -1 } 
	{ ap_return_39 sc_out sc_lv 14 signal -1 } 
	{ ap_return_40 sc_out sc_lv 14 signal -1 } 
	{ ap_return_41 sc_out sc_lv 14 signal -1 } 
	{ ap_return_42 sc_out sc_lv 14 signal -1 } 
	{ ap_return_43 sc_out sc_lv 14 signal -1 } 
	{ ap_return_44 sc_out sc_lv 14 signal -1 } 
	{ ap_return_45 sc_out sc_lv 14 signal -1 } 
	{ ap_return_46 sc_out sc_lv 14 signal -1 } 
	{ ap_return_47 sc_out sc_lv 14 signal -1 } 
	{ ap_return_48 sc_out sc_lv 14 signal -1 } 
	{ ap_return_49 sc_out sc_lv 14 signal -1 } 
	{ ap_return_50 sc_out sc_lv 14 signal -1 } 
	{ ap_return_51 sc_out sc_lv 14 signal -1 } 
	{ ap_return_52 sc_out sc_lv 14 signal -1 } 
	{ ap_ce sc_in sc_logic 1 ce -1 } 
}
set NewPortList {[ 
	{ "name": "ap_clk", "direction": "in", "datatype": "sc_logic", "bitwidth":1, "type": "clock", "bundle":{"name": "ap_clk", "role": "default" }} , 
 	{ "name": "ap_rst", "direction": "in", "datatype": "sc_logic", "bitwidth":1, "type": "reset", "bundle":{"name": "ap_rst", "role": "default" }} , 
 	{ "name": "conv_i_i_i576_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv_i_i_i576_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i542_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i542_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i503_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i503_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i464_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i464_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i425_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i425_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i386_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i386_i", "role": "default" }} , 
 	{ "name": "conv_i_i_i347_i", "direction": "in", "datatype": "sc_lv", "bitwidth":5, "type": "signal", "bundle":{"name": "conv_i_i_i347_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i317_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i317_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i278_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv8_i_i_i278_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i239_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i239_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i200_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i200_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i161_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i161_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i122_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i122_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i87_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i87_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i48_i", "direction": "in", "datatype": "sc_lv", "bitwidth":12, "type": "signal", "bundle":{"name": "conv8_i_i_i48_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i_i", "direction": "in", "datatype": "sc_lv", "bitwidth":11, "type": "signal", "bundle":{"name": "conv8_i_i_i_i", "role": "default" }} , 
 	{ "name": "ap_return_0", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_0", "role": "default" }} , 
 	{ "name": "ap_return_1", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_1", "role": "default" }} , 
 	{ "name": "ap_return_2", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_2", "role": "default" }} , 
 	{ "name": "ap_return_3", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_3", "role": "default" }} , 
 	{ "name": "ap_return_4", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_4", "role": "default" }} , 
 	{ "name": "ap_return_5", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_5", "role": "default" }} , 
 	{ "name": "ap_return_6", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_6", "role": "default" }} , 
 	{ "name": "ap_return_7", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_7", "role": "default" }} , 
 	{ "name": "ap_return_8", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_8", "role": "default" }} , 
 	{ "name": "ap_return_9", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_9", "role": "default" }} , 
 	{ "name": "ap_return_10", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_10", "role": "default" }} , 
 	{ "name": "ap_return_11", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_11", "role": "default" }} , 
 	{ "name": "ap_return_12", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_12", "role": "default" }} , 
 	{ "name": "ap_return_13", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_13", "role": "default" }} , 
 	{ "name": "ap_return_14", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_14", "role": "default" }} , 
 	{ "name": "ap_return_15", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_15", "role": "default" }} , 
 	{ "name": "ap_return_16", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_16", "role": "default" }} , 
 	{ "name": "ap_return_17", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_17", "role": "default" }} , 
 	{ "name": "ap_return_18", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_18", "role": "default" }} , 
 	{ "name": "ap_return_19", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_19", "role": "default" }} , 
 	{ "name": "ap_return_20", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_20", "role": "default" }} , 
 	{ "name": "ap_return_21", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_21", "role": "default" }} , 
 	{ "name": "ap_return_22", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_22", "role": "default" }} , 
 	{ "name": "ap_return_23", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_23", "role": "default" }} , 
 	{ "name": "ap_return_24", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_24", "role": "default" }} , 
 	{ "name": "ap_return_25", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_25", "role": "default" }} , 
 	{ "name": "ap_return_26", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_26", "role": "default" }} , 
 	{ "name": "ap_return_27", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_27", "role": "default" }} , 
 	{ "name": "ap_return_28", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_28", "role": "default" }} , 
 	{ "name": "ap_return_29", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_29", "role": "default" }} , 
 	{ "name": "ap_return_30", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_30", "role": "default" }} , 
 	{ "name": "ap_return_31", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_31", "role": "default" }} , 
 	{ "name": "ap_return_32", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_32", "role": "default" }} , 
 	{ "name": "ap_return_33", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_33", "role": "default" }} , 
 	{ "name": "ap_return_34", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_34", "role": "default" }} , 
 	{ "name": "ap_return_35", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_35", "role": "default" }} , 
 	{ "name": "ap_return_36", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_36", "role": "default" }} , 
 	{ "name": "ap_return_37", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_37", "role": "default" }} , 
 	{ "name": "ap_return_38", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_38", "role": "default" }} , 
 	{ "name": "ap_return_39", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_39", "role": "default" }} , 
 	{ "name": "ap_return_40", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_40", "role": "default" }} , 
 	{ "name": "ap_return_41", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_41", "role": "default" }} , 
 	{ "name": "ap_return_42", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_42", "role": "default" }} , 
 	{ "name": "ap_return_43", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_43", "role": "default" }} , 
 	{ "name": "ap_return_44", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_44", "role": "default" }} , 
 	{ "name": "ap_return_45", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_45", "role": "default" }} , 
 	{ "name": "ap_return_46", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_46", "role": "default" }} , 
 	{ "name": "ap_return_47", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_47", "role": "default" }} , 
 	{ "name": "ap_return_48", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_48", "role": "default" }} , 
 	{ "name": "ap_return_49", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_49", "role": "default" }} , 
 	{ "name": "ap_return_50", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_50", "role": "default" }} , 
 	{ "name": "ap_return_51", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_51", "role": "default" }} , 
 	{ "name": "ap_return_52", "direction": "out", "datatype": "sc_lv", "bitwidth":14, "type": "signal", "bundle":{"name": "ap_return_52", "role": "default" }} , 
 	{ "name": "ap_ce", "direction": "in", "datatype": "sc_logic", "bitwidth":1, "type": "ce", "bundle":{"name": "ap_ce", "role": "default" }}  ]}

set ArgLastReadFirstWriteLatency {
	dense_latency_ap_fixed_12_10_5_3_0_ap_fixed_14_12_5_3_0_config3_s {
		conv_i_i_i576_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i542_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i503_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i464_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i425_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i386_i {Type I LastRead 0 FirstWrite -1}
		conv_i_i_i347_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i317_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i278_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i239_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i200_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i161_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i122_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i87_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i48_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i_i {Type I LastRead 0 FirstWrite -1}}}

set hasDtUnsupportedChannel 0

set PerformanceInfo {[
	{"Name" : "Latency", "Min" : "5", "Max" : "5"}
	, {"Name" : "Interval", "Min" : "1", "Max" : "1"}
]}

set PipelineEnableSignalInfo {[
]}

set Spec2ImplPortList { 
	conv_i_i_i576_i { ap_none {  { conv_i_i_i576_i in_data 0 6 } } }
	conv8_i_i_i542_i { ap_none {  { conv8_i_i_i542_i in_data 0 3 } } }
	conv8_i_i_i503_i { ap_none {  { conv8_i_i_i503_i in_data 0 3 } } }
	conv8_i_i_i464_i { ap_none {  { conv8_i_i_i464_i in_data 0 3 } } }
	conv8_i_i_i425_i { ap_none {  { conv8_i_i_i425_i in_data 0 3 } } }
	conv8_i_i_i386_i { ap_none {  { conv8_i_i_i386_i in_data 0 3 } } }
	conv_i_i_i347_i { ap_none {  { conv_i_i_i347_i in_data 0 5 } } }
	conv8_i_i_i317_i { ap_none {  { conv8_i_i_i317_i in_data 0 7 } } }
	conv8_i_i_i278_i { ap_none {  { conv8_i_i_i278_i in_data 0 6 } } }
	conv8_i_i_i239_i { ap_none {  { conv8_i_i_i239_i in_data 0 3 } } }
	conv8_i_i_i200_i { ap_none {  { conv8_i_i_i200_i in_data 0 3 } } }
	conv8_i_i_i161_i { ap_none {  { conv8_i_i_i161_i in_data 0 3 } } }
	conv8_i_i_i122_i { ap_none {  { conv8_i_i_i122_i in_data 0 3 } } }
	conv8_i_i_i87_i { ap_none {  { conv8_i_i_i87_i in_data 0 3 } } }
	conv8_i_i_i48_i { ap_none {  { conv8_i_i_i48_i in_data 0 12 } } }
	conv8_i_i_i_i { ap_none {  { conv8_i_i_i_i in_data 0 11 } } }
}
