// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.2 (lin64) Build 6299465 Fri Nov 14 12:34:56 MST 2025
// Date        : Mon Aug  3 23:56:00 2026
// Host        : aq-21me000tge running 64-bit Ubuntu 24.04.4 LTS
// Command     : write_verilog -force -mode synth_stub
//               /home/aq/git/horus-ml-fpga/vivado/horus-ml-pitaya/horus-ml-pitaya.gen/sources_1/bd/pitaya_ml_bd/ip/pitaya_ml_bd_myproject_0_0/pitaya_ml_bd_myproject_0_0_stub.v
// Design      : pitaya_ml_bd_myproject_0_0
// Purpose     : Stub declaration of top-level module interface
// Device      : xc7z010clg400-1
// --------------------------------------------------------------------------------

// This empty module with port declaration file causes synthesis tools to infer a black box for IP.
// The synthesis directives are for Synopsys Synplify support to prevent IO buffer insertion.
// Please paste the declaration into a Verilog source file or add the file as an additional source.
(* CHECK_LICENSE_TYPE = "pitaya_ml_bd_myproject_0_0,myproject,{}" *) (* CORE_GENERATION_INFO = "pitaya_ml_bd_myproject_0_0,myproject,{x_ipProduct=Vivado 2025.2,x_ipVendor=xilinx.com,x_ipLibrary=hls,x_ipName=myproject,x_ipVersion=1.0,x_ipCoreRevision=2114723858,x_ipLanguage=VERILOG,x_ipSimLanguage=MIXED}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) 
(* IP_DEFINITION_SOURCE = "HLS" *) (* X_CORE_INFO = "myproject,Vivado 2025.2" *) (* hls_module = "yes" *) 
module pitaya_ml_bd_myproject_0_0(input_layer_ap_vld, layer12_out_0_ap_vld, 
  layer12_out_1_ap_vld, layer12_out_2_ap_vld, layer12_out_3_ap_vld, layer12_out_4_ap_vld, 
  ap_clk, ap_rst, ap_done, ap_idle, ap_ready, ap_start, input_layer, layer12_out_0, layer12_out_1, 
  layer12_out_2, layer12_out_3, layer12_out_4)
/* synthesis syn_black_box black_box_pad_pin="input_layer_ap_vld,layer12_out_0_ap_vld,layer12_out_1_ap_vld,layer12_out_2_ap_vld,layer12_out_3_ap_vld,layer12_out_4_ap_vld,ap_rst,ap_done,ap_idle,ap_ready,ap_start,input_layer[207:0],layer12_out_0[19:0],layer12_out_1[19:0],layer12_out_2[19:0],layer12_out_3[19:0],layer12_out_4[19:0]" */
/* synthesis syn_force_seq_prim="ap_clk" */;
  input input_layer_ap_vld;
  output layer12_out_0_ap_vld;
  output layer12_out_1_ap_vld;
  output layer12_out_2_ap_vld;
  output layer12_out_3_ap_vld;
  output layer12_out_4_ap_vld;
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 ap_clk CLK" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_clk, ASSOCIATED_RESET ap_rst, FREQ_HZ 50000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, CLK_DOMAIN pitaya_ml_bd_processing_system7_0_0_FCLK_CLK0, INSERT_VIP 0" *) input ap_clk /* synthesis syn_isclock = 1 */;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 ap_rst RST" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_rst, POLARITY ACTIVE_HIGH, INSERT_VIP 0" *) input ap_rst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl done" *) (* X_INTERFACE_MODE = "slave" *) output ap_done;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl idle" *) output ap_idle;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl ready" *) output ap_ready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl start" *) input ap_start;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 input_layer DATA" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME input_layer, LAYERED_METADATA undef" *) input [207:0]input_layer;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 layer12_out_0 DATA" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME layer12_out_0, LAYERED_METADATA undef" *) output [19:0]layer12_out_0;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 layer12_out_1 DATA" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME layer12_out_1, LAYERED_METADATA undef" *) output [19:0]layer12_out_1;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 layer12_out_2 DATA" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME layer12_out_2, LAYERED_METADATA undef" *) output [19:0]layer12_out_2;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 layer12_out_3 DATA" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME layer12_out_3, LAYERED_METADATA undef" *) output [19:0]layer12_out_3;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 layer12_out_4 DATA" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME layer12_out_4, LAYERED_METADATA undef" *) output [19:0]layer12_out_4;
endmodule
