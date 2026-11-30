`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// jet_sequencer
//
// Control state machine and buffers for the 16 -> 64 -> 32 -> 32 -> 5
// jet-tagging network.  The four generated layer modules run one after another.
// Keeping the sequencer separate makes jet_top a clean structural wrapper and
// gives the teaching block design a visible SM block.
//
// Handshake:
//   * pulse start for one clock
//   * supply 16 quantised features with x_valid=1, one per clock
//   * done pulses for one clock when the five logits are available
// -----------------------------------------------------------------------------
module jet_sequencer #(
    parameter integer DW = 16,
    parameter integer L1_IN = 16,
    parameter integer L1_OUT = 64,
    parameter integer L2_OUT = 32,
    parameter integer L3_OUT = 32,
    parameter integer L4_OUT = 5
) (
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [DW-1:0] x_in,
    input  wire x_valid,
    input  wire [L1_OUT*DW-1:0] y1_flat,
    input  wire y1_done,
    input  wire [L2_OUT*DW-1:0] y2_flat,
    input  wire y2_done,
    input  wire [L3_OUT*DW-1:0] y3_flat,
    input  wire y3_done,
    input  wire [L4_OUT*DW-1:0] y4_flat,
    input  wire y4_done,
    output reg  [L1_IN*DW-1:0] x_buf,
    output reg  [L1_OUT*DW-1:0] y1_buf,
    output reg  [L2_OUT*DW-1:0] y2_buf,
    output reg  [L3_OUT*DW-1:0] y3_buf,
    output wire [L4_OUT*DW-1:0] logits,
    output wire l1_start,
    output wire l2_start,
    output wire l3_start,
    output wire l4_start,
    output reg  done,
    output wire busy
);

    localparam [3:0] S_IDLE = 4'd0;
    localparam [3:0] S_LOAD = 4'd1;
    localparam [3:0] S_L1_START = 4'd2;
    localparam [3:0] S_L1_WAIT = 4'd3;
    localparam [3:0] S_L2_START = 4'd4;
    localparam [3:0] S_L2_WAIT = 4'd5;
    localparam [3:0] S_L3_START = 4'd6;
    localparam [3:0] S_L3_WAIT = 4'd7;
    localparam [3:0] S_L4_START = 4'd8;
    localparam [3:0] S_L4_WAIT = 4'd9;
    localparam [3:0] S_DONE = 4'd10;

    reg [3:0] state;
    integer load_idx;
    reg [L4_OUT*DW-1:0] logits_buf;

    assign logits = logits_buf;
    assign busy = (state != S_IDLE) && (state != S_DONE);

    assign l1_start = (state == S_L1_START);
    assign l2_start = (state == S_L2_START);
    assign l3_start = (state == S_L3_START);
    assign l4_start = (state == S_L4_START);

    always @(posedge clk) begin
        if (rst) begin
            state <= S_IDLE;
            done <= 1'b0;
            load_idx <= 0;
            x_buf <= {(L1_IN*DW){1'b0}};
            y1_buf <= {(L1_OUT*DW){1'b0}};
            y2_buf <= {(L2_OUT*DW){1'b0}};
            y3_buf <= {(L3_OUT*DW){1'b0}};
            logits_buf <= {(L4_OUT*DW){1'b0}};
        end else begin
            done <= 1'b0;

            case (state)
                S_IDLE: begin
                    if (start) begin
                        load_idx <= 0;
                        state <= S_LOAD;
                    end
                end

                S_LOAD: begin
                    if (x_valid) begin
                        x_buf[load_idx*DW +: DW] <= x_in;
                        if (load_idx == L1_IN - 1) begin
                            state <= S_L1_START;
                        end else begin
                            load_idx <= load_idx + 1;
                        end
                    end
                end

                S_L1_START: state <= S_L1_WAIT;

                S_L1_WAIT: begin
                    if (y1_done) begin
                        y1_buf <= y1_flat;
                        state <= S_L2_START;
                    end
                end

                S_L2_START: state <= S_L2_WAIT;

                S_L2_WAIT: begin
                    if (y2_done) begin
                        y2_buf <= y2_flat;
                        state <= S_L3_START;
                    end
                end

                S_L3_START: state <= S_L3_WAIT;

                S_L3_WAIT: begin
                    if (y3_done) begin
                        y3_buf <= y3_flat;
                        state <= S_L4_START;
                    end
                end

                S_L4_START: state <= S_L4_WAIT;

                S_L4_WAIT: begin
                    if (y4_done) begin
                        logits_buf <= y4_flat;
                        done <= 1'b1;
                        state <= S_DONE;
                    end
                end

                S_DONE: begin
                    if (start) begin
                        load_idx <= 0;
                        state <= S_LOAD;
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
