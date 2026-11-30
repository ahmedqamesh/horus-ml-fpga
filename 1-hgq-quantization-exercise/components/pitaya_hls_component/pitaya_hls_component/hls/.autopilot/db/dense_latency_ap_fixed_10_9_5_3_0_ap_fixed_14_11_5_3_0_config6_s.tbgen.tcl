set moduleName dense_latency_ap_fixed_10_9_5_3_0_ap_fixed_14_11_5_3_0_config6_s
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
set C_modelName {dense_latency<ap_fixed<10, 9, 5, 3, 0>, ap_fixed<14, 11, 5, 3, 0>, config6>}
set C_modelType { int 378 }
set ap_memory_interface_dict [dict create]
set C_modelArgList {
	{ conv8_i_i_i2180_i int 6 regular  }
	{ conv8_i_i_i2141_i int 8 regular  }
	{ conv8_i_i_i2102_i int 8 regular  }
	{ conv8_i_i_i2063_i int 2 regular  }
	{ conv8_i_i_i1996_i int 9 regular  }
	{ conv8_i_i_i1957_i int 8 regular  }
	{ conv8_i_i_i1904_i int 8 regular  }
	{ conv8_i_i_i1865_i int 8 regular  }
	{ conv8_i_i_i1826_i int 6 regular  }
	{ conv8_i_i_i1785_i int 8 regular  }
	{ conv8_i_i_i1746_i int 2 regular  }
	{ conv8_i_i_i1707_i int 2 regular  }
	{ conv8_i_i_i1668_i int 6 regular  }
	{ conv8_i_i_i1629_i int 2 regular  }
	{ conv8_i_i_i1590_i int 7 regular  }
	{ conv8_i_i_i1551_i int 3 regular  }
	{ conv8_i_i_i1512_i int 7 regular  }
	{ conv8_i_i_i1434_i int 7 regular  }
	{ conv8_i_i_i1395_i int 9 regular  }
	{ conv8_i_i_i1356_i int 3 regular  }
	{ conv8_i_i_i1317_i int 8 regular  }
	{ conv8_i_i_i1278_i int 7 regular  }
	{ conv8_i_i_i1239_i int 9 regular  }
	{ conv8_i_i_i1188_i int 4 regular  }
	{ conv8_i_i_i1149_i int 9 regular  }
	{ conv8_i_i_i1096_i int 8 regular  }
	{ conv8_i_i_i1057_i int 6 regular  }
	{ conv8_i_i_i1004_i int 8 regular  }
	{ conv8_i_i_i965_i int 5 regular  }
	{ conv8_i_i_i928_i int 5 regular  }
	{ conv8_i_i_i889_i int 7 regular  }
	{ conv8_i_i_i836_i int 9 regular  }
	{ conv8_i_i_i797_i int 2 regular  }
	{ conv8_i_i_i758_i int 7 regular  }
	{ conv8_i_i_i719_i int 2 regular  }
	{ conv8_i_i_i680_i int 3 regular  }
	{ conv_i_i_i640_i int 9 regular  }
	{ conv8_i_i_i606_i int 8 regular  }
	{ conv8_i_i_i569_i int 7 regular  }
	{ conv8_i_i_i530_i int 9 regular  }
	{ conv8_i_i_i491_i int 6 regular  }
	{ conv8_i_i_i452_i int 8 regular  }
	{ conv4_i_i_i_i433_i int 10 regular  }
	{ conv8_i_i_i380_i int 8 regular  }
	{ conv8_i_i_i343_i int 9 regular  }
	{ conv8_i_i_i290_i int 8 regular  }
	{ conv8_i_i_i253_i int 2 regular  }
	{ conv8_i_i_i215_i int 8 regular  }
	{ conv8_i_i_i177_i int 6 regular  }
	{ conv8_i_i_i138_i int 8 regular  }
	{ conv_i_i_i104_i int 4 regular  }
	{ conv8_i_i_i59_i int 8 regular  }
	{ conv8_i_i_i_i74 int 3 regular  }
}
set hasAXIMCache 0
set l_AXIML2Cache [list]
set AXIMCacheInstDict [dict create]
set C_modelArgMapList {[ 
	{ "Name" : "conv8_i_i_i2180_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i2141_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i2102_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i2063_i", "interface" : "wire", "bitwidth" : 2, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1996_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1957_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1904_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1865_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1826_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1785_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1746_i", "interface" : "wire", "bitwidth" : 2, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1707_i", "interface" : "wire", "bitwidth" : 2, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1668_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1629_i", "interface" : "wire", "bitwidth" : 2, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1590_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1551_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1512_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1434_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1395_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1356_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1317_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1278_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1239_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1188_i", "interface" : "wire", "bitwidth" : 4, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1149_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1096_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1057_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i1004_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i965_i", "interface" : "wire", "bitwidth" : 5, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i928_i", "interface" : "wire", "bitwidth" : 5, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i889_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i836_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i797_i", "interface" : "wire", "bitwidth" : 2, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i758_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i719_i", "interface" : "wire", "bitwidth" : 2, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i680_i", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "conv_i_i_i640_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i606_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i569_i", "interface" : "wire", "bitwidth" : 7, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i530_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i491_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i452_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv4_i_i_i_i433_i", "interface" : "wire", "bitwidth" : 10, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i380_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i343_i", "interface" : "wire", "bitwidth" : 9, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i290_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i253_i", "interface" : "wire", "bitwidth" : 2, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i215_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i177_i", "interface" : "wire", "bitwidth" : 6, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i138_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv_i_i_i104_i", "interface" : "wire", "bitwidth" : 4, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i59_i", "interface" : "wire", "bitwidth" : 8, "direction" : "READONLY"} , 
 	{ "Name" : "conv8_i_i_i_i74", "interface" : "wire", "bitwidth" : 3, "direction" : "READONLY"} , 
 	{ "Name" : "ap_return", "interface" : "wire", "bitwidth" : 378} ]}
# RTL Port declarations: 
set portNum 83
set portList { 
	{ ap_clk sc_in sc_logic 1 clock -1 } 
	{ ap_rst sc_in sc_logic 1 reset -1 active_high_sync } 
	{ conv8_i_i_i2180_i sc_in sc_lv 6 signal 0 } 
	{ conv8_i_i_i2141_i sc_in sc_lv 8 signal 1 } 
	{ conv8_i_i_i2102_i sc_in sc_lv 8 signal 2 } 
	{ conv8_i_i_i2063_i sc_in sc_lv 2 signal 3 } 
	{ conv8_i_i_i1996_i sc_in sc_lv 9 signal 4 } 
	{ conv8_i_i_i1957_i sc_in sc_lv 8 signal 5 } 
	{ conv8_i_i_i1904_i sc_in sc_lv 8 signal 6 } 
	{ conv8_i_i_i1865_i sc_in sc_lv 8 signal 7 } 
	{ conv8_i_i_i1826_i sc_in sc_lv 6 signal 8 } 
	{ conv8_i_i_i1785_i sc_in sc_lv 8 signal 9 } 
	{ conv8_i_i_i1746_i sc_in sc_lv 2 signal 10 } 
	{ conv8_i_i_i1707_i sc_in sc_lv 2 signal 11 } 
	{ conv8_i_i_i1668_i sc_in sc_lv 6 signal 12 } 
	{ conv8_i_i_i1629_i sc_in sc_lv 2 signal 13 } 
	{ conv8_i_i_i1590_i sc_in sc_lv 7 signal 14 } 
	{ conv8_i_i_i1551_i sc_in sc_lv 3 signal 15 } 
	{ conv8_i_i_i1512_i sc_in sc_lv 7 signal 16 } 
	{ conv8_i_i_i1434_i sc_in sc_lv 7 signal 17 } 
	{ conv8_i_i_i1395_i sc_in sc_lv 9 signal 18 } 
	{ conv8_i_i_i1356_i sc_in sc_lv 3 signal 19 } 
	{ conv8_i_i_i1317_i sc_in sc_lv 8 signal 20 } 
	{ conv8_i_i_i1278_i sc_in sc_lv 7 signal 21 } 
	{ conv8_i_i_i1239_i sc_in sc_lv 9 signal 22 } 
	{ conv8_i_i_i1188_i sc_in sc_lv 4 signal 23 } 
	{ conv8_i_i_i1149_i sc_in sc_lv 9 signal 24 } 
	{ conv8_i_i_i1096_i sc_in sc_lv 8 signal 25 } 
	{ conv8_i_i_i1057_i sc_in sc_lv 6 signal 26 } 
	{ conv8_i_i_i1004_i sc_in sc_lv 8 signal 27 } 
	{ conv8_i_i_i965_i sc_in sc_lv 5 signal 28 } 
	{ conv8_i_i_i928_i sc_in sc_lv 5 signal 29 } 
	{ conv8_i_i_i889_i sc_in sc_lv 7 signal 30 } 
	{ conv8_i_i_i836_i sc_in sc_lv 9 signal 31 } 
	{ conv8_i_i_i797_i sc_in sc_lv 2 signal 32 } 
	{ conv8_i_i_i758_i sc_in sc_lv 7 signal 33 } 
	{ conv8_i_i_i719_i sc_in sc_lv 2 signal 34 } 
	{ conv8_i_i_i680_i sc_in sc_lv 3 signal 35 } 
	{ conv_i_i_i640_i sc_in sc_lv 9 signal 36 } 
	{ conv8_i_i_i606_i sc_in sc_lv 8 signal 37 } 
	{ conv8_i_i_i569_i sc_in sc_lv 7 signal 38 } 
	{ conv8_i_i_i530_i sc_in sc_lv 9 signal 39 } 
	{ conv8_i_i_i491_i sc_in sc_lv 6 signal 40 } 
	{ conv8_i_i_i452_i sc_in sc_lv 8 signal 41 } 
	{ conv4_i_i_i_i433_i sc_in sc_lv 10 signal 42 } 
	{ conv8_i_i_i380_i sc_in sc_lv 8 signal 43 } 
	{ conv8_i_i_i343_i sc_in sc_lv 9 signal 44 } 
	{ conv8_i_i_i290_i sc_in sc_lv 8 signal 45 } 
	{ conv8_i_i_i253_i sc_in sc_lv 2 signal 46 } 
	{ conv8_i_i_i215_i sc_in sc_lv 8 signal 47 } 
	{ conv8_i_i_i177_i sc_in sc_lv 6 signal 48 } 
	{ conv8_i_i_i138_i sc_in sc_lv 8 signal 49 } 
	{ conv_i_i_i104_i sc_in sc_lv 4 signal 50 } 
	{ conv8_i_i_i59_i sc_in sc_lv 8 signal 51 } 
	{ conv8_i_i_i_i74 sc_in sc_lv 3 signal 52 } 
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
	{ ap_ce sc_in sc_logic 1 ce -1 } 
}
set NewPortList {[ 
	{ "name": "ap_clk", "direction": "in", "datatype": "sc_logic", "bitwidth":1, "type": "clock", "bundle":{"name": "ap_clk", "role": "default" }} , 
 	{ "name": "ap_rst", "direction": "in", "datatype": "sc_logic", "bitwidth":1, "type": "reset", "bundle":{"name": "ap_rst", "role": "default" }} , 
 	{ "name": "conv8_i_i_i2180_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv8_i_i_i2180_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i2141_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i2141_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i2102_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i2102_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i2063_i", "direction": "in", "datatype": "sc_lv", "bitwidth":2, "type": "signal", "bundle":{"name": "conv8_i_i_i2063_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1996_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv8_i_i_i1996_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1957_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i1957_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1904_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i1904_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1865_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i1865_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1826_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv8_i_i_i1826_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1785_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i1785_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1746_i", "direction": "in", "datatype": "sc_lv", "bitwidth":2, "type": "signal", "bundle":{"name": "conv8_i_i_i1746_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1707_i", "direction": "in", "datatype": "sc_lv", "bitwidth":2, "type": "signal", "bundle":{"name": "conv8_i_i_i1707_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1668_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv8_i_i_i1668_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1629_i", "direction": "in", "datatype": "sc_lv", "bitwidth":2, "type": "signal", "bundle":{"name": "conv8_i_i_i1629_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1590_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i1590_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1551_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i1551_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1512_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i1512_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1434_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i1434_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1395_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv8_i_i_i1395_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1356_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i1356_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1317_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i1317_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1278_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i1278_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1239_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv8_i_i_i1239_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1188_i", "direction": "in", "datatype": "sc_lv", "bitwidth":4, "type": "signal", "bundle":{"name": "conv8_i_i_i1188_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1149_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv8_i_i_i1149_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1096_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i1096_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1057_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv8_i_i_i1057_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i1004_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i1004_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i965_i", "direction": "in", "datatype": "sc_lv", "bitwidth":5, "type": "signal", "bundle":{"name": "conv8_i_i_i965_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i928_i", "direction": "in", "datatype": "sc_lv", "bitwidth":5, "type": "signal", "bundle":{"name": "conv8_i_i_i928_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i889_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i889_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i836_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv8_i_i_i836_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i797_i", "direction": "in", "datatype": "sc_lv", "bitwidth":2, "type": "signal", "bundle":{"name": "conv8_i_i_i797_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i758_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i758_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i719_i", "direction": "in", "datatype": "sc_lv", "bitwidth":2, "type": "signal", "bundle":{"name": "conv8_i_i_i719_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i680_i", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i680_i", "role": "default" }} , 
 	{ "name": "conv_i_i_i640_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv_i_i_i640_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i606_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i606_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i569_i", "direction": "in", "datatype": "sc_lv", "bitwidth":7, "type": "signal", "bundle":{"name": "conv8_i_i_i569_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i530_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv8_i_i_i530_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i491_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv8_i_i_i491_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i452_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i452_i", "role": "default" }} , 
 	{ "name": "conv4_i_i_i_i433_i", "direction": "in", "datatype": "sc_lv", "bitwidth":10, "type": "signal", "bundle":{"name": "conv4_i_i_i_i433_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i380_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i380_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i343_i", "direction": "in", "datatype": "sc_lv", "bitwidth":9, "type": "signal", "bundle":{"name": "conv8_i_i_i343_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i290_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i290_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i253_i", "direction": "in", "datatype": "sc_lv", "bitwidth":2, "type": "signal", "bundle":{"name": "conv8_i_i_i253_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i215_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i215_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i177_i", "direction": "in", "datatype": "sc_lv", "bitwidth":6, "type": "signal", "bundle":{"name": "conv8_i_i_i177_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i138_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i138_i", "role": "default" }} , 
 	{ "name": "conv_i_i_i104_i", "direction": "in", "datatype": "sc_lv", "bitwidth":4, "type": "signal", "bundle":{"name": "conv_i_i_i104_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i59_i", "direction": "in", "datatype": "sc_lv", "bitwidth":8, "type": "signal", "bundle":{"name": "conv8_i_i_i59_i", "role": "default" }} , 
 	{ "name": "conv8_i_i_i_i74", "direction": "in", "datatype": "sc_lv", "bitwidth":3, "type": "signal", "bundle":{"name": "conv8_i_i_i_i74", "role": "default" }} , 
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
 	{ "name": "ap_ce", "direction": "in", "datatype": "sc_logic", "bitwidth":1, "type": "ce", "bundle":{"name": "ap_ce", "role": "default" }}  ]}

set ArgLastReadFirstWriteLatency {
	dense_latency_ap_fixed_10_9_5_3_0_ap_fixed_14_11_5_3_0_config6_s {
		conv8_i_i_i2180_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i2141_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i2102_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i2063_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1996_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1957_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1904_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1865_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1826_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1785_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1746_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1707_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1668_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1629_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1590_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1551_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1512_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1434_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1395_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1356_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1317_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1278_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1239_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1188_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1149_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1096_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1057_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i1004_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i965_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i928_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i889_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i836_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i797_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i758_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i719_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i680_i {Type I LastRead 0 FirstWrite -1}
		conv_i_i_i640_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i606_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i569_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i530_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i491_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i452_i {Type I LastRead 0 FirstWrite -1}
		conv4_i_i_i_i433_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i380_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i343_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i290_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i253_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i215_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i177_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i138_i {Type I LastRead 0 FirstWrite -1}
		conv_i_i_i104_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i59_i {Type I LastRead 0 FirstWrite -1}
		conv8_i_i_i_i74 {Type I LastRead 0 FirstWrite -1}}}

set hasDtUnsupportedChannel 0

set PerformanceInfo {[
	{"Name" : "Latency", "Min" : "9", "Max" : "9"}
	, {"Name" : "Interval", "Min" : "1", "Max" : "1"}
]}

set PipelineEnableSignalInfo {[
]}

set Spec2ImplPortList { 
	conv8_i_i_i2180_i { ap_none {  { conv8_i_i_i2180_i in_data 0 6 } } }
	conv8_i_i_i2141_i { ap_none {  { conv8_i_i_i2141_i in_data 0 8 } } }
	conv8_i_i_i2102_i { ap_none {  { conv8_i_i_i2102_i in_data 0 8 } } }
	conv8_i_i_i2063_i { ap_none {  { conv8_i_i_i2063_i in_data 0 2 } } }
	conv8_i_i_i1996_i { ap_none {  { conv8_i_i_i1996_i in_data 0 9 } } }
	conv8_i_i_i1957_i { ap_none {  { conv8_i_i_i1957_i in_data 0 8 } } }
	conv8_i_i_i1904_i { ap_none {  { conv8_i_i_i1904_i in_data 0 8 } } }
	conv8_i_i_i1865_i { ap_none {  { conv8_i_i_i1865_i in_data 0 8 } } }
	conv8_i_i_i1826_i { ap_none {  { conv8_i_i_i1826_i in_data 0 6 } } }
	conv8_i_i_i1785_i { ap_none {  { conv8_i_i_i1785_i in_data 0 8 } } }
	conv8_i_i_i1746_i { ap_none {  { conv8_i_i_i1746_i in_data 0 2 } } }
	conv8_i_i_i1707_i { ap_none {  { conv8_i_i_i1707_i in_data 0 2 } } }
	conv8_i_i_i1668_i { ap_none {  { conv8_i_i_i1668_i in_data 0 6 } } }
	conv8_i_i_i1629_i { ap_none {  { conv8_i_i_i1629_i in_data 0 2 } } }
	conv8_i_i_i1590_i { ap_none {  { conv8_i_i_i1590_i in_data 0 7 } } }
	conv8_i_i_i1551_i { ap_none {  { conv8_i_i_i1551_i in_data 0 3 } } }
	conv8_i_i_i1512_i { ap_none {  { conv8_i_i_i1512_i in_data 0 7 } } }
	conv8_i_i_i1434_i { ap_none {  { conv8_i_i_i1434_i in_data 0 7 } } }
	conv8_i_i_i1395_i { ap_none {  { conv8_i_i_i1395_i in_data 0 9 } } }
	conv8_i_i_i1356_i { ap_none {  { conv8_i_i_i1356_i in_data 0 3 } } }
	conv8_i_i_i1317_i { ap_none {  { conv8_i_i_i1317_i in_data 0 8 } } }
	conv8_i_i_i1278_i { ap_none {  { conv8_i_i_i1278_i in_data 0 7 } } }
	conv8_i_i_i1239_i { ap_none {  { conv8_i_i_i1239_i in_data 0 9 } } }
	conv8_i_i_i1188_i { ap_none {  { conv8_i_i_i1188_i in_data 0 4 } } }
	conv8_i_i_i1149_i { ap_none {  { conv8_i_i_i1149_i in_data 0 9 } } }
	conv8_i_i_i1096_i { ap_none {  { conv8_i_i_i1096_i in_data 0 8 } } }
	conv8_i_i_i1057_i { ap_none {  { conv8_i_i_i1057_i in_data 0 6 } } }
	conv8_i_i_i1004_i { ap_none {  { conv8_i_i_i1004_i in_data 0 8 } } }
	conv8_i_i_i965_i { ap_none {  { conv8_i_i_i965_i in_data 0 5 } } }
	conv8_i_i_i928_i { ap_none {  { conv8_i_i_i928_i in_data 0 5 } } }
	conv8_i_i_i889_i { ap_none {  { conv8_i_i_i889_i in_data 0 7 } } }
	conv8_i_i_i836_i { ap_none {  { conv8_i_i_i836_i in_data 0 9 } } }
	conv8_i_i_i797_i { ap_none {  { conv8_i_i_i797_i in_data 0 2 } } }
	conv8_i_i_i758_i { ap_none {  { conv8_i_i_i758_i in_data 0 7 } } }
	conv8_i_i_i719_i { ap_none {  { conv8_i_i_i719_i in_data 0 2 } } }
	conv8_i_i_i680_i { ap_none {  { conv8_i_i_i680_i in_data 0 3 } } }
	conv_i_i_i640_i { ap_none {  { conv_i_i_i640_i in_data 0 9 } } }
	conv8_i_i_i606_i { ap_none {  { conv8_i_i_i606_i in_data 0 8 } } }
	conv8_i_i_i569_i { ap_none {  { conv8_i_i_i569_i in_data 0 7 } } }
	conv8_i_i_i530_i { ap_none {  { conv8_i_i_i530_i in_data 0 9 } } }
	conv8_i_i_i491_i { ap_none {  { conv8_i_i_i491_i in_data 0 6 } } }
	conv8_i_i_i452_i { ap_none {  { conv8_i_i_i452_i in_data 0 8 } } }
	conv4_i_i_i_i433_i { ap_none {  { conv4_i_i_i_i433_i in_data 0 10 } } }
	conv8_i_i_i380_i { ap_none {  { conv8_i_i_i380_i in_data 0 8 } } }
	conv8_i_i_i343_i { ap_none {  { conv8_i_i_i343_i in_data 0 9 } } }
	conv8_i_i_i290_i { ap_none {  { conv8_i_i_i290_i in_data 0 8 } } }
	conv8_i_i_i253_i { ap_none {  { conv8_i_i_i253_i in_data 0 2 } } }
	conv8_i_i_i215_i { ap_none {  { conv8_i_i_i215_i in_data 0 8 } } }
	conv8_i_i_i177_i { ap_none {  { conv8_i_i_i177_i in_data 0 6 } } }
	conv8_i_i_i138_i { ap_none {  { conv8_i_i_i138_i in_data 0 8 } } }
	conv_i_i_i104_i { ap_none {  { conv_i_i_i104_i in_data 0 4 } } }
	conv8_i_i_i59_i { ap_none {  { conv8_i_i_i59_i in_data 0 8 } } }
	conv8_i_i_i_i74 { ap_none {  { conv8_i_i_i_i74 in_data 0 3 } } }
}
