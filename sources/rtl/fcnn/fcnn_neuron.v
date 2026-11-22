`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// fcnn_neuron
//
// One neuron of a fully connected layer.  The neuron owns a small ROM with its
// own weights and bias and computes
//
//     y = activation( bias + sum_i x[i] * w[i] )
//
// Inputs are accepted for NUM_INPUTS consecutive cycles.  The datapath is
// pipelined (capture -> multiply-accumulate) so one multiply-accumulate is
// issued per clock.  The product and the accumulator are written as one
// expression so that Vivado can map the whole operation to a single DSP48.
// The final sum is registered before the activation so that the wide add and
// the saturating shift do not share a single clock cycle.
//
// All values are signed fixed point.  Inputs and weights share FRAC_BITS
// fractional bits; the accumulator is wide enough to keep the full product
// precision.  The result is saturated back to OUT_WIDTH and, when RELU is set,
// negative values are clamped to zero.
// -----------------------------------------------------------------------------
module fcnn_neuron #(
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
    output reg  signed [OUT_WIDTH-1:0] out_data,
    output reg  out_valid
);

    localparam integer AW = (NUM_INPUTS <= 1) ? 1 : $clog2(NUM_INPUTS);
    localparam signed [ACC_WIDTH:0] MAX_OUT = (64'sd1 <<< (OUT_WIDTH - 1)) - 1;
    localparam signed [ACC_WIDTH:0] MIN_OUT = -(64'sd1 <<< (OUT_WIDTH - 1));

    // ------------------------------------------------------------------
    // Per-neuron constants
    // ------------------------------------------------------------------
    reg signed [W_WIDTH-1:0] weight_mem [0:NUM_INPUTS-1];
    reg signed [OUT_WIDTH-1:0] bias_mem [0:0];

    initial begin
        $readmemh(WEIGHT_FILE, weight_mem);
        $readmemh(BIAS_FILE, bias_mem);
    end

    wire signed [ACC_WIDTH-1:0] bias_ext = {
        {(ACC_WIDTH-OUT_WIDTH){bias_mem[0][OUT_WIDTH-1]}}, bias_mem[0]
    };
    wire signed [ACC_WIDTH-1:0] bias_shifted = bias_ext <<< FRAC_BITS;

    // ------------------------------------------------------------------
    // Datapath registers
    // ------------------------------------------------------------------
    reg [AW-1:0] addr;
    reg [AW:0] count;
    reg signed [IN_WIDTH-1:0] x_d;
    reg signed [W_WIDTH-1:0] w_q;
    reg signed [ACC_WIDTH-1:0] acc;
    reg signed [ACC_WIDTH:0] sum_d;
    reg v1;
    reg final_d;

    wire accept = in_valid && (count < NUM_INPUTS);
    wire signed [IN_WIDTH+W_WIDTH-1:0] mult = x_d * w_q;
    wire signed [ACC_WIDTH:0] last_sum = acc + mult;

    function signed [OUT_WIDTH-1:0] activate;
        input signed [ACC_WIDTH:0] value;
        reg signed [ACC_WIDTH:0] shifted;
        begin
            shifted = value >>> FRAC_BITS;
            if (shifted > MAX_OUT)
                activate = MAX_OUT[OUT_WIDTH-1:0];
            else if (shifted < MIN_OUT)
                activate = MIN_OUT[OUT_WIDTH-1:0];
            else
                activate = shifted[OUT_WIDTH-1:0];

            if ((RELU != 0) && (activate < 0))
                activate = {OUT_WIDTH{1'b0}};
        end
    endfunction

    always @(posedge clk) begin
        if (rst || clear) begin
            addr <= {AW{1'b0}};
            count <= {(AW+1){1'b0}};
            x_d <= {IN_WIDTH{1'b0}};
            w_q <= {W_WIDTH{1'b0}};
            acc <= {ACC_WIDTH{1'b0}};
            sum_d <= {(ACC_WIDTH+1){1'b0}};
            v1 <= 1'b0;
            final_d <= 1'b0;
            out_data <= {OUT_WIDTH{1'b0}};
            out_valid <= 1'b0;
        end else begin
            v1 <= accept;
            final_d <= 1'b0;
            out_valid <= 1'b0;

            if (accept) begin
                x_d <= in_data;
                w_q <= weight_mem[addr];
                if (count == 0)
                    acc <= bias_shifted;
                count <= count + 1'b1;
                if (count < (NUM_INPUTS - 1))
                    addr <= addr + 1'b1;
            end

            if (v1) begin
                if ((count == NUM_INPUTS) && !accept) begin
                    // Last product of the vector: register the sum so that the
                    // 48-bit add and the activation/saturation logic are in
                    // separate clock cycles.
                    sum_d <= last_sum;
                    final_d <= 1'b1;
                end else begin
                    acc <= last_sum;
                end
            end

            if (final_d) begin
                out_data <= activate(sum_d);
                out_valid <= 1'b1;
            end
        end
    end

endmodule
