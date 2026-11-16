`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// jet_neuron_lane
//
// A physical neuron lane that can evaluate several logical output neurons one
// after another.  The lane owns the weights and biases for all outputs that
// map to it.  neuron_sel selects which output is being evaluated:
//
//     weight address = neuron_sel * NUM_INPUTS + input_index
//     bias index     = neuron_sel
//
// The datapath is the same pipelined multiply-accumulate used by fcnn_neuron.
// One product is issued per clock and the result is saturated back to
// OUT_WIDTH and optionally passed through ReLU.
// -----------------------------------------------------------------------------
module jet_neuron_lane #(
    parameter integer NUM_INPUTS = 16,
    parameter integer NUM_NEURONS = 4,
    parameter integer SEL_WIDTH = (NUM_NEURONS <= 1) ? 1 : $clog2(NUM_NEURONS),
    parameter integer IN_WIDTH = 16,
    parameter integer W_WIDTH = 16,
    parameter integer ACC_WIDTH = 48,
    parameter integer OUT_WIDTH = 16,
    parameter integer FRAC_BITS = 9,
    parameter integer RELU = 1,
    parameter WEIGHT_FILE = "mem/jl1_lane0_w.mem",
    parameter BIAS_FILE = "mem/jl1_lane0_b.mem"
) (
    input  wire clk,
    input  wire rst,
    input  wire clear,
    input  wire [SEL_WIDTH-1:0] neuron_sel,
    input  wire signed [IN_WIDTH-1:0] in_data,
    input  wire in_valid,
    output reg  signed [OUT_WIDTH-1:0] out_data,
    output reg  out_valid
);

    localparam integer MEM_DEPTH = NUM_INPUTS * NUM_NEURONS;
    localparam integer AW = (MEM_DEPTH <= 1) ? 1 : $clog2(MEM_DEPTH);
    localparam signed [ACC_WIDTH:0] MAX_OUT = (64'sd1 <<< (OUT_WIDTH - 1)) - 1;
    localparam signed [ACC_WIDTH:0] MIN_OUT = -(64'sd1 <<< (OUT_WIDTH - 1));

    reg signed [W_WIDTH-1:0] weight_mem [0:MEM_DEPTH-1];
    reg signed [OUT_WIDTH-1:0] bias_mem [0:NUM_NEURONS-1];

    initial begin
        $readmemh(WEIGHT_FILE, weight_mem);
        $readmemh(BIAS_FILE, bias_mem);
    end

    wire signed [ACC_WIDTH-1:0] bias_ext = {
        {(ACC_WIDTH-OUT_WIDTH){bias_mem[neuron_sel][OUT_WIDTH-1]}}, bias_mem[neuron_sel]
    };
    wire signed [ACC_WIDTH-1:0] bias_shifted = bias_ext <<< FRAC_BITS;

    reg [AW:0] count;
    reg signed [IN_WIDTH-1:0] x_d;
    reg signed [W_WIDTH-1:0] w_q;
    reg signed [ACC_WIDTH-1:0] acc;
    reg signed [ACC_WIDTH:0] final_sum;
    reg final_valid;
    reg v1;

    wire accept = in_valid && (count < NUM_INPUTS);
    wire [AW-1:0] w_addr = (neuron_sel * NUM_INPUTS) + count[AW-1:0];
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
            count <= {(AW+1){1'b0}};
            x_d <= {IN_WIDTH{1'b0}};
            w_q <= {W_WIDTH{1'b0}};
            acc <= {ACC_WIDTH{1'b0}};
            final_sum <= {(ACC_WIDTH+1){1'b0}};
            final_valid <= 1'b0;
            v1 <= 1'b0;
            out_data <= {OUT_WIDTH{1'b0}};
            out_valid <= 1'b0;
        end else begin
            v1 <= accept;
            out_valid <= 1'b0;

            // Register the final sum before the shift/saturate/ReLU stage so
            // the DSP output does not have to reach out_data in one clock.
            if (final_valid) begin
                out_data <= activate(final_sum);
                out_valid <= 1'b1;
                final_valid <= 1'b0;
            end

            if (accept) begin
                x_d <= in_data;
                w_q <= weight_mem[w_addr];
                if (count == 0)
                    acc <= bias_shifted;
                count <= count + 1'b1;
            end

            if (v1) begin
                if ((count == NUM_INPUTS) && !accept) begin
                    final_sum <= last_sum;
                    final_valid <= 1'b1;
                end else begin
                    acc <= last_sum;
                end
            end
        end
    end

endmodule
