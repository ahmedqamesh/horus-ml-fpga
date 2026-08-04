//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.2 (lin64) Build 6299465 Fri Nov 14 12:34:56 MST 2025
//Date        : Sun Aug  2 16:38:26 2026
//Host        : aq-21me000tge running 64-bit Ubuntu 24.04.4 LTS
//Command     : generate_target bd_0.bd
//Design      : bd_0
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CORE_GENERATION_INFO = "bd_0,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=bd_0,x_ipVersion=1.00.a,x_ipLanguage=VERILOG,numBlks=1,numReposBlks=1,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=1,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=USER,synth_mode=Hierarchical}" *) (* HW_HANDOFF = "bd_0.hwdef" *) 
module bd_0
   (ap_clk,
    ap_ctrl_done,
    ap_ctrl_idle,
    ap_ctrl_ready,
    ap_ctrl_start,
    ap_rst,
    input_layer,
    input_layer_ap_vld,
    layer12_out_0,
    layer12_out_0_ap_vld,
    layer12_out_1,
    layer12_out_1_ap_vld,
    layer12_out_2,
    layer12_out_2_ap_vld,
    layer12_out_3,
    layer12_out_3_ap_vld,
    layer12_out_4,
    layer12_out_4_ap_vld);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK.AP_CLK CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CLK.AP_CLK, ASSOCIATED_RESET ap_rst, CLK_DOMAIN bd_0_ap_clk_0, FREQ_HZ 200000000.0, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0" *) input ap_clk;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl done" *) (* X_INTERFACE_MODE = "Slave" *) output ap_ctrl_done;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl idle" *) output ap_ctrl_idle;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl ready" *) output ap_ctrl_ready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl start" *) input ap_ctrl_start;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 RST.AP_RST RST" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME RST.AP_RST, INSERT_VIP 0, POLARITY ACTIVE_HIGH" *) input ap_rst;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.INPUT_LAYER DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.INPUT_LAYER, LAYERED_METADATA undef" *) input [207:0]input_layer;
  input input_layer_ap_vld;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.LAYER12_OUT_0 DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.LAYER12_OUT_0, LAYERED_METADATA undef" *) output [19:0]layer12_out_0;
  output layer12_out_0_ap_vld;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.LAYER12_OUT_1 DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.LAYER12_OUT_1, LAYERED_METADATA undef" *) output [19:0]layer12_out_1;
  output layer12_out_1_ap_vld;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.LAYER12_OUT_2 DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.LAYER12_OUT_2, LAYERED_METADATA undef" *) output [19:0]layer12_out_2;
  output layer12_out_2_ap_vld;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.LAYER12_OUT_3 DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.LAYER12_OUT_3, LAYERED_METADATA undef" *) output [19:0]layer12_out_3;
  output layer12_out_3_ap_vld;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.LAYER12_OUT_4 DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.LAYER12_OUT_4, LAYERED_METADATA undef" *) output [19:0]layer12_out_4;
  output layer12_out_4_ap_vld;

  wire ap_clk;
  wire ap_ctrl_done;
  wire ap_ctrl_idle;
  wire ap_ctrl_ready;
  wire ap_ctrl_start;
  wire ap_rst;
  wire [207:0]input_layer;
  wire input_layer_ap_vld;
  wire [19:0]layer12_out_0;
  wire layer12_out_0_ap_vld;
  wire [19:0]layer12_out_1;
  wire layer12_out_1_ap_vld;
  wire [19:0]layer12_out_2;
  wire layer12_out_2_ap_vld;
  wire [19:0]layer12_out_3;
  wire layer12_out_3_ap_vld;
  wire [19:0]layer12_out_4;
  wire layer12_out_4_ap_vld;

  bd_0_hls_inst_0 hls_inst
       (.ap_clk(ap_clk),
        .ap_done(ap_ctrl_done),
        .ap_idle(ap_ctrl_idle),
        .ap_ready(ap_ctrl_ready),
        .ap_rst(ap_rst),
        .ap_start(ap_ctrl_start),
        .input_layer(input_layer),
        .input_layer_ap_vld(input_layer_ap_vld),
        .layer12_out_0(layer12_out_0),
        .layer12_out_0_ap_vld(layer12_out_0_ap_vld),
        .layer12_out_1(layer12_out_1),
        .layer12_out_1_ap_vld(layer12_out_1_ap_vld),
        .layer12_out_2(layer12_out_2),
        .layer12_out_2_ap_vld(layer12_out_2_ap_vld),
        .layer12_out_3(layer12_out_3),
        .layer12_out_3_ap_vld(layer12_out_3_ap_vld),
        .layer12_out_4(layer12_out_4),
        .layer12_out_4_ap_vld(layer12_out_4_ap_vld));
endmodule
