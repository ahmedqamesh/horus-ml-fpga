`timescale 1ns / 1ps

module jet_neuron_lane_bd #(
    parameter integer NUM_INPUTS = 16,
    parameter integer OUTPUTS_PER_LANE = 4,
    parameter integer SEL_WIDTH = (OUTPUTS_PER_LANE <= 1) ? 1 : $clog2(OUTPUTS_PER_LANE),
    parameter integer DW = 16,
    parameter integer ACC_WIDTH = 48,
    parameter integer FRAC_BITS = 9,
    parameter integer RELU = 1,
    parameter WEIGHT_FILE = "mem/jl1_lane0_w.mem",
    parameter BIAS_FILE = "mem/jl1_lane0_b.mem"
) (
    input wire clk,
    input wire rst,
    input wire clear,
    input wire [SEL_WIDTH-1:0] neuron_sel,
    input wire signed [DW-1:0] in_data,
    input wire in_valid,
    output wire signed [DW-1:0] out_data,
    output wire out_valid
);
    jet_neuron_lane #(
        .NUM_INPUTS(NUM_INPUTS),
        .NUM_NEURONS(OUTPUTS_PER_LANE),
        .SEL_WIDTH(SEL_WIDTH),
        .IN_WIDTH(DW),
        .W_WIDTH(DW),
        .ACC_WIDTH(ACC_WIDTH),
        .OUT_WIDTH(DW),
        .FRAC_BITS(FRAC_BITS),
        .RELU(RELU),
        .WEIGHT_FILE(WEIGHT_FILE),
        .BIAS_FILE(BIAS_FILE)
    ) u_lane (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .neuron_sel(neuron_sel),
        .in_data(in_data),
        .in_valid(in_valid),
        .out_data(out_data),
        .out_valid(out_valid)
    );
endmodule

module jet_layer_ctrl_bd #(
    parameter integer NUM_INPUTS = 16,
    parameter integer NUM_OUTPUTS = 64,
    parameter integer NUM_LANES = 16,
    parameter integer OUTPUTS_PER_LANE = 4,
    parameter integer SEL_WIDTH = (OUTPUTS_PER_LANE <= 1) ? 1 : $clog2(OUTPUTS_PER_LANE),
    parameter integer DW = 16
) (
    input wire clk,
    input wire rst,
    input wire start,
    input wire [NUM_INPUTS*DW-1:0] x_in,
    output wire [NUM_OUTPUTS*DW-1:0] y_out,
    output wire done,
    output wire busy,
    output wire [SEL_WIDTH-1:0] lane_sel,
    output wire lane_clear,
    output wire lane_in_valid,
    output wire signed [DW-1:0] lane_in_data,
    input wire [NUM_LANES*DW-1:0] lane_out,
    input wire [NUM_LANES-1:0] lane_out_valid
);
    jet_layer_ctrl #(
        .NUM_INPUTS(NUM_INPUTS),
        .NUM_OUTPUTS(NUM_OUTPUTS),
        .NUM_LANES(NUM_LANES),
        .OUTPUTS_PER_LANE(OUTPUTS_PER_LANE),
        .SEL_WIDTH(SEL_WIDTH),
        .DW(DW)
    ) u_ctrl (
        .clk(clk),
        .rst(rst),
        .start(start),
        .x_in(x_in),
        .y_out(y_out),
        .done(done),
        .busy(busy),
        .lane_sel(lane_sel),
        .lane_clear(lane_clear),
        .lane_in_valid(lane_in_valid),
        .lane_in_data(lane_in_data),
        .lane_out(lane_out),
        .lane_out_valid(lane_out_valid)
    );
endmodule

module jet_logical_neuron #(
    parameter integer LOGICAL_NEURON_INDEX = 0,
    parameter integer INDEX_WIDTH = 6
) (
    output wire [INDEX_WIDTH-1:0] neuron_index
);
    assign neuron_index = LOGICAL_NEURON_INDEX;
endmodule
