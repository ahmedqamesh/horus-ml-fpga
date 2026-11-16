`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// jet_top
//
// Structural top level for the 16 -> 64 -> 32 -> 32 -> 5 jet-tagging network.
// The four generated layer modules run one after another.  Each layer contains
// a bank of physical neuron lanes and internally loops over its output passes.
// The control state machine and buffers live in jet_sequencer.
//
// Handshake:
//   * pulse start for one clock
//   * supply 16 quantised features with x_valid=1, one per clock
//   * done pulses for one clock when the five logits are available
// -----------------------------------------------------------------------------
`include "jet_params.vh"

module jet_top (
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [`JET_DW-1:0] x_in,
    input  wire x_valid,
    output wire [`JET_L4_OUT*`JET_DW-1:0] logits,
    output wire done,
    output wire busy
);

    localparam integer DW = `JET_DW;
    localparam integer L1_IN = `JET_L1_IN;
    localparam integer L1_OUT = `JET_L1_OUT;
    localparam integer L2_OUT = `JET_L2_OUT;
    localparam integer L3_OUT = `JET_L3_OUT;
    localparam integer L4_OUT = `JET_L4_OUT;

    wire [L1_IN*DW-1:0] x_buf;
    wire [L1_OUT*DW-1:0] y1_buf;
    wire [L2_OUT*DW-1:0] y2_buf;
    wire [L3_OUT*DW-1:0] y3_buf;

    wire [L1_OUT*DW-1:0] y1_flat;
    wire [L2_OUT*DW-1:0] y2_flat;
    wire [L3_OUT*DW-1:0] y3_flat;
    wire [L4_OUT*DW-1:0] y4_flat;
    wire l1_done;
    wire l2_done;
    wire l3_done;
    wire l4_done;
    wire l1_start;
    wire l2_start;
    wire l3_start;
    wire l4_start;

    jet_sequencer #(
        .DW(DW),
        .L1_IN(L1_IN),
        .L1_OUT(L1_OUT),
        .L2_OUT(L2_OUT),
        .L3_OUT(L3_OUT),
        .L4_OUT(L4_OUT)
    ) u_sequencer (
        .clk(clk),
        .rst(rst),
        .start(start),
        .x_in(x_in),
        .x_valid(x_valid),
        .y1_flat(y1_flat),
        .y1_done(l1_done),
        .y2_flat(y2_flat),
        .y2_done(l2_done),
        .y3_flat(y3_flat),
        .y3_done(l3_done),
        .y4_flat(y4_flat),
        .y4_done(l4_done),
        .x_buf(x_buf),
        .y1_buf(y1_buf),
        .y2_buf(y2_buf),
        .y3_buf(y3_buf),
        .logits(logits),
        .l1_start(l1_start),
        .l2_start(l2_start),
        .l3_start(l3_start),
        .l4_start(l4_start),
        .done(done),
        .busy(busy)
    );

    jet_layer1 u_layer1 (
        .clk(clk),
        .rst(rst),
        .start(l1_start),
        .x_in(x_buf),
        .y_out(y1_flat),
        .done(l1_done),
        .busy()
    );

    jet_layer2 u_layer2 (
        .clk(clk),
        .rst(rst),
        .start(l2_start),
        .x_in(y1_buf),
        .y_out(y2_flat),
        .done(l2_done),
        .busy()
    );

    jet_layer3 u_layer3 (
        .clk(clk),
        .rst(rst),
        .start(l3_start),
        .x_in(y2_buf),
        .y_out(y3_flat),
        .done(l3_done),
        .busy()
    );

    jet_layer4 u_layer4 (
        .clk(clk),
        .rst(rst),
        .start(l4_start),
        .x_in(y3_buf),
        .y_out(y4_flat),
        .done(l4_done),
        .busy()
    );

endmodule
