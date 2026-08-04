//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.2 (lin64) Build 6299465 Fri Nov 14 12:34:56 MST 2025
//Date        : Sun Aug  2 16:38:26 2026
//Host        : aq-21me000tge running 64-bit Ubuntu 24.04.4 LTS
//Command     : generate_target bd_0_wrapper.bd
//Design      : bd_0_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module bd_0_wrapper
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
  input ap_clk;
  output ap_ctrl_done;
  output ap_ctrl_idle;
  output ap_ctrl_ready;
  input ap_ctrl_start;
  input ap_rst;
  input [207:0]input_layer;
  input input_layer_ap_vld;
  output [19:0]layer12_out_0;
  output layer12_out_0_ap_vld;
  output [19:0]layer12_out_1;
  output layer12_out_1_ap_vld;
  output [19:0]layer12_out_2;
  output layer12_out_2_ap_vld;
  output [19:0]layer12_out_3;
  output layer12_out_3_ap_vld;
  output [19:0]layer12_out_4;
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

  bd_0 bd_0_i
       (.ap_clk(ap_clk),
        .ap_ctrl_done(ap_ctrl_done),
        .ap_ctrl_idle(ap_ctrl_idle),
        .ap_ctrl_ready(ap_ctrl_ready),
        .ap_ctrl_start(ap_ctrl_start),
        .ap_rst(ap_rst),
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
