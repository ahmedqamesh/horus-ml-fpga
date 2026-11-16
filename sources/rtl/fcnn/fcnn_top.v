`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// fcnn_top
//
// Structural top level for the MNIST fully connected network.  Each layer is a
// bank of neurons that all evaluate in parallel; the layers themselves run one
// after another.  The control state machine and all buffers live in
// fcnn_sequencer, so this module is deliberately just the wiring between that
// block and the three generated layer blocks.
//
// Handshake:
//   * pulse start for one clock to begin a new inference
//   * supply FCNN_L1_IN values with x_valid=1 (one per clock)
//   * done pulses for one clock when the ten logits are available
//   * logits stay stable until the next inference starts
//
// The generated layer modules and fcnn_params.vh are produced by
// scripts/8_export_fcnn_rtl.py.
// -----------------------------------------------------------------------------
`include "fcnn_params.vh"

module fcnn_top (
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [`FCNN_DW-1:0] x_in,
    input  wire x_valid,
    output wire [`FCNN_L3_OUT*`FCNN_DW-1:0] logits,
    output wire done,
    output wire busy
);

    localparam integer DW = `FCNN_DW;
    localparam integer L1_IN = `FCNN_L1_IN;
    localparam integer L1_OUT = `FCNN_L1_OUT;
    localparam integer L2_IN = `FCNN_L2_IN;
    localparam integer L2_OUT = `FCNN_L2_OUT;
    localparam integer L3_IN = `FCNN_L3_IN;
    localparam integer L3_OUT = `FCNN_L3_OUT;

    wire [L1_OUT*DW-1:0] y1_flat;
    wire [L2_OUT*DW-1:0] y2_flat;
    wire [L3_OUT*DW-1:0] y3_flat;
    wire y1_valid;
    wire y2_valid;
    wire y3_valid;

    wire signed [DW-1:0] l1_data;
    wire signed [DW-1:0] l2_data;
    wire signed [DW-1:0] l3_data;
    wire l1_valid;
    wire l2_valid;
    wire l3_valid;
    wire l1_clear;
    wire l2_clear;
    wire l3_clear;

    fcnn_sequencer #(
        .DW(DW),
        .L1_IN(L1_IN),
        .L1_OUT(L1_OUT),
        .L2_IN(L2_IN),
        .L2_OUT(L2_OUT),
        .L3_IN(L3_IN),
        .L3_OUT(L3_OUT)
    ) u_sequencer (
        .clk(clk),
        .rst(rst),
        .start(start),
        .x_in(x_in),
        .x_valid(x_valid),
        .y1_flat(y1_flat),
        .y1_valid(y1_valid),
        .y2_flat(y2_flat),
        .y2_valid(y2_valid),
        .y3_flat(y3_flat),
        .y3_valid(y3_valid),
        .l1_data(l1_data),
        .l1_valid(l1_valid),
        .l2_data(l2_data),
        .l2_valid(l2_valid),
        .l3_data(l3_data),
        .l3_valid(l3_valid),
        .l1_clear(l1_clear),
        .l2_clear(l2_clear),
        .l3_clear(l3_clear),
        .logits(logits),
        .done(done),
        .busy(busy)
    );

    fcnn_layer1 u_layer1 (
        .clk(clk),
        .rst(rst),
        .clear(l1_clear),
        .x_in(l1_data),
        .x_valid(l1_valid),
        .y_out(y1_flat),
        .y_valid(y1_valid)
    );

    fcnn_layer2 u_layer2 (
        .clk(clk),
        .rst(rst),
        .clear(l2_clear),
        .x_in(l2_data),
        .x_valid(l2_valid),
        .y_out(y2_flat),
        .y_valid(y2_valid)
    );

    fcnn_layer3 u_layer3 (
        .clk(clk),
        .rst(rst),
        .clear(l3_clear),
        .x_in(l3_data),
        .x_valid(l3_valid),
        .y_out(y3_flat),
        .y_valid(y3_valid)
    );

endmodule
