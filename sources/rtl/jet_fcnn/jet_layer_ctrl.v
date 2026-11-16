`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// jet_layer_ctrl
//
// Shared controller for one fully connected layer of the jet-tagging network.
// It stores the layer input, streams it NUM_INPUTS times per output pass, and
// collects the results from NUM_LANES physical neuron lanes.
//
// The logical outputs are split into PASSES = NUM_OUTPUTS / NUM_LANES groups.
// During pass p, lane l evaluates logical neuron p*NUM_LANES + l.  The lane
// sees neuron_sel = p, which selects its weight and bias slice.
// -----------------------------------------------------------------------------
module jet_layer_ctrl #(
    parameter integer NUM_INPUTS = 16,
    parameter integer NUM_OUTPUTS = 64,
    parameter integer NUM_LANES = 16,
    parameter integer OUTPUTS_PER_LANE = 4,
    parameter integer SEL_WIDTH = (OUTPUTS_PER_LANE <= 1) ? 1 : $clog2(OUTPUTS_PER_LANE),
    parameter integer DW = 16
) (
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire [NUM_INPUTS*DW-1:0] x_in,
    output reg  [NUM_OUTPUTS*DW-1:0] y_out,
    output reg  done,
    output wire busy,
    output reg  [SEL_WIDTH-1:0] lane_sel,
    output reg  lane_clear,
    output reg  lane_in_valid,
    output reg  signed [DW-1:0] lane_in_data,
    input  wire [NUM_LANES*DW-1:0] lane_out,
    input  wire [NUM_LANES-1:0] lane_out_valid
);

    localparam integer PASSES = NUM_OUTPUTS / NUM_LANES;
    localparam integer PW = (PASSES <= 1) ? 1 : $clog2(PASSES);
    localparam integer IW = (NUM_INPUTS <= 1) ? 1 : $clog2(NUM_INPUTS);

    localparam [2:0] S_IDLE = 3'd0;
    localparam [2:0] S_CLEAR = 3'd1;
    localparam [2:0] S_STREAM = 3'd2;
    localparam [2:0] S_WAIT = 3'd3;
    localparam [2:0] S_DONE = 3'd4;

    reg [2:0] state;
    reg [IW-1:0] in_idx;
    reg [PW-1:0] pass;
    reg [NUM_INPUTS*DW-1:0] x_buf;
    reg [NUM_OUTPUTS*DW-1:0] y_buf;

    integer lane;
    wire all_valid = &lane_out_valid;

    assign busy = (state != S_IDLE) && (state != S_DONE);

    always @* begin
        y_out = y_buf;
    end

    always @(posedge clk) begin
        if (rst) begin
            state <= S_IDLE;
            done <= 1'b0;
            in_idx <= {IW{1'b0}};
            pass <= {PW{1'b0}};
            x_buf <= {(NUM_INPUTS*DW){1'b0}};
            y_buf <= {(NUM_OUTPUTS*DW){1'b0}};
            lane_sel <= {SEL_WIDTH{1'b0}};
            lane_clear <= 1'b0;
            lane_in_valid <= 1'b0;
            lane_in_data <= {DW{1'b0}};
        end else begin
            done <= 1'b0;
            lane_clear <= 1'b0;
            lane_in_valid <= 1'b0;

            case (state)
                S_IDLE: begin
                    if (start) begin
                        x_buf <= x_in;
                        in_idx <= {IW{1'b0}};
                        pass <= {PW{1'b0}};
                        state <= S_CLEAR;
                    end
                end

                S_CLEAR: begin
                    lane_clear <= 1'b1;
                    state <= S_STREAM;
                end

                S_STREAM: begin
                    lane_sel <= pass;
                    lane_in_valid <= 1'b1;
                    lane_in_data <= x_buf[in_idx*DW +: DW];
                    if (in_idx == NUM_INPUTS - 1) begin
                        state <= S_WAIT;
                    end else begin
                        in_idx <= in_idx + 1'b1;
                    end
                end

                S_WAIT: begin
                    lane_sel <= pass;
                    if (all_valid) begin
                        for (lane = 0; lane < NUM_LANES; lane = lane + 1) begin
                            y_buf[(pass*NUM_LANES + lane)*DW +: DW] <=
                                lane_out[lane*DW +: DW];
                        end
                        if (pass == PASSES - 1) begin
                            state <= S_DONE;
                        end else begin
                            pass <= pass + 1'b1;
                            in_idx <= {IW{1'b0}};
                            state <= S_CLEAR;
                        end
                    end
                end

                S_DONE: begin
                    done <= 1'b1;
                    state <= S_IDLE;
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
