`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// fcnn_sequencer
//
// Control state machine and buffers for the MNIST fully connected network.
// Keeping the sequencer separate makes the top level a clean structural
// wrapper: one sequencer block plus one block per layer.  This is also the
// structure used by the teaching block design.
//
// The sequencer owns the input buffer, the two hidden-activation buffers and
// the output-logit buffer.  It streams one value per clock into the current
// layer, waits for that layer's y_valid, captures the result, and advances to
// the next layer.
//
// Handshake (same as fcnn_top):
//   * pulse start for one clock to begin a new inference
//   * supply L1_IN values with x_valid=1 (one per clock)
//   * done pulses for one clock when the L3_OUT logits are available
//   * logits stay stable until the next inference starts
// -----------------------------------------------------------------------------
module fcnn_sequencer #(
    parameter integer DW = 16,
    parameter integer L1_IN = 784,
    parameter integer L1_OUT = 16,
    parameter integer L2_IN = 16,
    parameter integer L2_OUT = 16,
    parameter integer L3_IN = 16,
    parameter integer L3_OUT = 10
) (
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [DW-1:0] x_in,
    input  wire x_valid,
    input  wire [L1_OUT*DW-1:0] y1_flat,
    input  wire y1_valid,
    input  wire [L2_OUT*DW-1:0] y2_flat,
    input  wire y2_valid,
    input  wire [L3_OUT*DW-1:0] y3_flat,
    input  wire y3_valid,
    output reg  signed [DW-1:0] l1_data,
    output reg  l1_valid,
    output reg  signed [DW-1:0] l2_data,
    output wire l2_valid,
    output reg  signed [DW-1:0] l3_data,
    output wire l3_valid,
    output wire l1_clear,
    output wire l2_clear,
    output wire l3_clear,
    output wire [L3_OUT*DW-1:0] logits,
    output reg  done,
    output wire busy
);

    localparam [3:0] S_IDLE     = 4'd0;
    localparam [3:0] S_LOAD     = 4'd1;
    localparam [3:0] S_L1       = 4'd2;
    localparam [3:0] S_L1_WAIT  = 4'd3;
    localparam [3:0] S_L2       = 4'd4;
    localparam [3:0] S_L2_WAIT  = 4'd5;
    localparam [3:0] S_L3       = 4'd6;
    localparam [3:0] S_L3_WAIT  = 4'd7;
    localparam [3:0] S_DONE     = 4'd8;

    reg [3:0] state;
    integer load_idx;
    integer stream_idx;
    integer i;

    (* ram_style = "block" *) reg signed [DW-1:0] x_buf [0:L1_IN-1];
    reg signed [DW-1:0] y1_buf [0:L1_OUT-1];
    reg signed [DW-1:0] y2_buf [0:L2_OUT-1];
    reg signed [DW-1:0] logits_buf [0:L3_OUT-1];

    // The large input buffer has a registered read so that Vivado can infer a
    // block RAM. The read data and its valid flag are therefore delayed by one
    // clock relative to the S_L1 address counter. The small inter-layer
    // buffers stay combinational because their storage cost is negligible.
    always @(posedge clk) begin
        if (rst)
            l1_data <= {DW{1'b0}};
        else if (state == S_L1)
            l1_data <= x_buf[stream_idx];
    end

    always @(posedge clk) begin
        if (rst)
            l1_valid <= 1'b0;
        else
            l1_valid <= (state == S_L1);
    end

    always @* begin
        l2_data = y1_buf[0];
        l3_data = y2_buf[0];

        if (stream_idx < L2_IN)
            l2_data = y1_buf[stream_idx];
        if (stream_idx < L3_IN)
            l3_data = y2_buf[stream_idx];
    end

    assign l2_valid = (state == S_L2) && (stream_idx < L2_IN);
    assign l3_valid = (state == S_L3) && (stream_idx < L3_IN);

    assign l1_clear = (state == S_IDLE) || (state == S_LOAD);
    assign l2_clear = l1_clear || (state == S_L1) || (state == S_L1_WAIT);
    assign l3_clear = l2_clear || (state == S_L2) || (state == S_L2_WAIT);
    assign busy = (state != S_IDLE) && (state != S_DONE);

    genvar gi;
    generate
        for (gi = 0; gi < L3_OUT; gi = gi + 1) begin : g_pack_logits
            assign logits[(gi+1)*DW-1:gi*DW] = logits_buf[gi];
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            state <= S_IDLE;
            done <= 1'b0;
            load_idx <= 0;
            stream_idx <= 0;
        end else begin
            case (state)
                S_IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        load_idx <= 0;
                        stream_idx <= 0;
                        state <= S_LOAD;
                    end
                end

                S_LOAD: begin
                    if (x_valid) begin
                        x_buf[load_idx] <= x_in;
                        if (load_idx == L1_IN - 1) begin
                            stream_idx <= 0;
                            state <= S_L1;
                        end else begin
                            load_idx <= load_idx + 1;
                        end
                    end
                end

                S_L1: begin
                    if (stream_idx == L1_IN - 1) begin
                        stream_idx <= 0;
                        state <= S_L1_WAIT;
                    end else begin
                        stream_idx <= stream_idx + 1;
                    end
                end

                S_L1_WAIT: begin
                    if (y1_valid) begin
                        for (i = 0; i < L1_OUT; i = i + 1)
                            y1_buf[i] <= y1_flat[i*DW +: DW];
                        stream_idx <= 0;
                        state <= S_L2;
                    end
                end

                S_L2: begin
                    if (stream_idx == L2_IN - 1) begin
                        stream_idx <= 0;
                        state <= S_L2_WAIT;
                    end else begin
                        stream_idx <= stream_idx + 1;
                    end
                end

                S_L2_WAIT: begin
                    if (y2_valid) begin
                        for (i = 0; i < L2_OUT; i = i + 1)
                            y2_buf[i] <= y2_flat[i*DW +: DW];
                        stream_idx <= 0;
                        state <= S_L3;
                    end
                end

                S_L3: begin
                    if (stream_idx == L3_IN - 1) begin
                        stream_idx <= 0;
                        state <= S_L3_WAIT;
                    end else begin
                        stream_idx <= stream_idx + 1;
                    end
                end

                S_L3_WAIT: begin
                    if (y3_valid) begin
                        for (i = 0; i < L3_OUT; i = i + 1)
                            logits_buf[i] <= y3_flat[i*DW +: DW];
                        done <= 1'b1;
                        state <= S_DONE;
                    end
                end

                S_DONE: begin
                    done <= 1'b0;
                    if (start) begin
                        load_idx <= 0;
                        stream_idx <= 0;
                        state <= S_LOAD;
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
