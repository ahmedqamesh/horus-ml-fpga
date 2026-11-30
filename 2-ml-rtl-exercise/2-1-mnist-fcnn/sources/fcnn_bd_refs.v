`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// fcnn_bd_refs
//
// Parameterized wrappers used by the teaching block design.
//
// The neuron wrapper exposes per-neuron configuration in IP Integrator.
//
// They are visualization helpers only; the plain-RTL synthesis top remains
// fcnn_top.
// -----------------------------------------------------------------------------
module fcnn_neuron_bd #(
    parameter integer NUM_INPUTS = 784,
    parameter integer IN_WIDTH = 16,
    parameter integer W_WIDTH = 16,
    parameter integer ACC_WIDTH = 48,
    parameter integer OUT_WIDTH = 16,
    parameter integer FRAC_BITS = 9,
    parameter integer RELU = 1,
    parameter WEIGHT_FILE = "mem/w1_0.mem",
    parameter BIAS_FILE = "mem/b1_0.mem"
) (
    input  wire clk,
    input  wire rst,
    input  wire clear,
    input  wire signed [IN_WIDTH-1:0] in_data,
    input  wire in_valid,
    output wire signed [OUT_WIDTH-1:0] out_data,
    output wire out_valid
);
    fcnn_neuron #(
        .NUM_INPUTS(NUM_INPUTS),
        .IN_WIDTH(IN_WIDTH),
        .W_WIDTH(W_WIDTH),
        .ACC_WIDTH(ACC_WIDTH),
        .OUT_WIDTH(OUT_WIDTH),
        .FRAC_BITS(FRAC_BITS),
        .RELU(RELU),
        .WEIGHT_FILE(WEIGHT_FILE),
        .BIAS_FILE(BIAS_FILE)
    ) u_neuron (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .in_data(in_data),
        .in_valid(in_valid),
        .out_data(out_data),
        .out_valid(out_valid)
    );

endmodule
