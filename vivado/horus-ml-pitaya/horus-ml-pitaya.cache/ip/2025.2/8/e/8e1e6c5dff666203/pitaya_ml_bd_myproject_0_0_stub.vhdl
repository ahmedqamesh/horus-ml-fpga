-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2025.2 (lin64) Build 6299465 Fri Nov 14 12:34:56 MST 2025
-- Date        : Mon Aug  3 23:55:59 2026
-- Host        : aq-21me000tge running 64-bit Ubuntu 24.04.4 LTS
-- Command     : write_vhdl -force -mode synth_stub -rename_top decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix -prefix
--               decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix_ pitaya_ml_bd_myproject_0_0_stub.vhdl
-- Design      : pitaya_ml_bd_myproject_0_0
-- Purpose     : Stub declaration of top-level module interface
-- Device      : xc7z010clg400-1
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix is
  Port ( 
    input_layer_ap_vld : in STD_LOGIC;
    layer12_out_0_ap_vld : out STD_LOGIC;
    layer12_out_1_ap_vld : out STD_LOGIC;
    layer12_out_2_ap_vld : out STD_LOGIC;
    layer12_out_3_ap_vld : out STD_LOGIC;
    layer12_out_4_ap_vld : out STD_LOGIC;
    ap_clk : in STD_LOGIC;
    ap_rst : in STD_LOGIC;
    ap_done : out STD_LOGIC;
    ap_idle : out STD_LOGIC;
    ap_ready : out STD_LOGIC;
    ap_start : in STD_LOGIC;
    input_layer : in STD_LOGIC_VECTOR ( 207 downto 0 );
    layer12_out_0 : out STD_LOGIC_VECTOR ( 19 downto 0 );
    layer12_out_1 : out STD_LOGIC_VECTOR ( 19 downto 0 );
    layer12_out_2 : out STD_LOGIC_VECTOR ( 19 downto 0 );
    layer12_out_3 : out STD_LOGIC_VECTOR ( 19 downto 0 );
    layer12_out_4 : out STD_LOGIC_VECTOR ( 19 downto 0 )
  );

  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix : entity is "pitaya_ml_bd_myproject_0_0,myproject,{}";
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix : entity is "pitaya_ml_bd_myproject_0_0,myproject,{x_ipProduct=Vivado 2025.2,x_ipVendor=xilinx.com,x_ipLibrary=hls,x_ipName=myproject,x_ipVersion=1.0,x_ipCoreRevision=2114723858,x_ipLanguage=VERILOG,x_ipSimLanguage=MIXED}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix : entity is "HLS";
  attribute hls_module : string;
  attribute hls_module of decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix : entity is "yes";
end decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix;

architecture stub of decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix is
  attribute syn_black_box : boolean;
  attribute black_box_pad_pin : string;
  attribute syn_black_box of stub : architecture is true;
  attribute black_box_pad_pin of stub : architecture is "input_layer_ap_vld,layer12_out_0_ap_vld,layer12_out_1_ap_vld,layer12_out_2_ap_vld,layer12_out_3_ap_vld,layer12_out_4_ap_vld,ap_clk,ap_rst,ap_done,ap_idle,ap_ready,ap_start,input_layer[207:0],layer12_out_0[19:0],layer12_out_1[19:0],layer12_out_2[19:0],layer12_out_3[19:0],layer12_out_4[19:0]";
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of ap_clk : signal is "xilinx.com:signal:clock:1.0 ap_clk CLK";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of ap_clk : signal is "slave";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of ap_clk : signal is "XIL_INTERFACENAME ap_clk, ASSOCIATED_RESET ap_rst, FREQ_HZ 50000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, CLK_DOMAIN pitaya_ml_bd_processing_system7_0_0_FCLK_CLK0, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of ap_rst : signal is "xilinx.com:signal:reset:1.0 ap_rst RST";
  attribute X_INTERFACE_MODE of ap_rst : signal is "slave";
  attribute X_INTERFACE_PARAMETER of ap_rst : signal is "XIL_INTERFACENAME ap_rst, POLARITY ACTIVE_HIGH, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of ap_done : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl done";
  attribute X_INTERFACE_MODE of ap_done : signal is "slave";
  attribute X_INTERFACE_INFO of ap_idle : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl idle";
  attribute X_INTERFACE_INFO of ap_ready : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl ready";
  attribute X_INTERFACE_INFO of ap_start : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl start";
  attribute X_INTERFACE_INFO of input_layer : signal is "xilinx.com:signal:data:1.0 input_layer DATA";
  attribute X_INTERFACE_MODE of input_layer : signal is "slave";
  attribute X_INTERFACE_PARAMETER of input_layer : signal is "XIL_INTERFACENAME input_layer, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of layer12_out_0 : signal is "xilinx.com:signal:data:1.0 layer12_out_0 DATA";
  attribute X_INTERFACE_MODE of layer12_out_0 : signal is "master";
  attribute X_INTERFACE_PARAMETER of layer12_out_0 : signal is "XIL_INTERFACENAME layer12_out_0, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of layer12_out_1 : signal is "xilinx.com:signal:data:1.0 layer12_out_1 DATA";
  attribute X_INTERFACE_MODE of layer12_out_1 : signal is "master";
  attribute X_INTERFACE_PARAMETER of layer12_out_1 : signal is "XIL_INTERFACENAME layer12_out_1, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of layer12_out_2 : signal is "xilinx.com:signal:data:1.0 layer12_out_2 DATA";
  attribute X_INTERFACE_MODE of layer12_out_2 : signal is "master";
  attribute X_INTERFACE_PARAMETER of layer12_out_2 : signal is "XIL_INTERFACENAME layer12_out_2, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of layer12_out_3 : signal is "xilinx.com:signal:data:1.0 layer12_out_3 DATA";
  attribute X_INTERFACE_MODE of layer12_out_3 : signal is "master";
  attribute X_INTERFACE_PARAMETER of layer12_out_3 : signal is "XIL_INTERFACENAME layer12_out_3, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of layer12_out_4 : signal is "xilinx.com:signal:data:1.0 layer12_out_4 DATA";
  attribute X_INTERFACE_MODE of layer12_out_4 : signal is "master";
  attribute X_INTERFACE_PARAMETER of layer12_out_4 : signal is "XIL_INTERFACENAME layer12_out_4, LAYERED_METADATA undef";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of stub : architecture is "myproject,Vivado 2025.2";
begin
end;
