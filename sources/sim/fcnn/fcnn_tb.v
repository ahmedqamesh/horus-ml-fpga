`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// Self-checking testbench for the MNIST FCNN.
//
// It reads the vectors produced by scripts/8_export_fcnn_rtl.py, runs every
// sample through fcnn_top, and compares the ten hardware logits with the exact
// fixed-point golden model (bit-for-bit).
// -----------------------------------------------------------------------------
`include "test_config.vh"

module fcnn_tb;

    localparam integer DW = `FCNN_DW;
    localparam integer L1_IN = `FCNN_L1_IN;
    localparam integer L3_OUT = `FCNN_L3_OUT;
    localparam integer NUM_SAMPLES = `FCNN_SIM_SAMPLES;

    reg clk = 1'b0;
    reg rst = 1'b1;
    reg start = 1'b0;
    reg x_valid = 1'b0;
    reg signed [DW-1:0] x_in = {DW{1'b0}};

    wire [L3_OUT*DW-1:0] logits;
    wire done;
    wire busy;

    reg signed [DW-1:0] inputs [0:`FCNN_SIM_INPUT_WORDS-1];
    reg signed [DW-1:0] expected [0:`FCNN_SIM_OUTPUT_WORDS-1];
    reg [7:0] labels [0:NUM_SAMPLES-1];

    integer sample;
    integer k;
    integer input_base;
    integer output_base;
    integer errors;
    integer total_errors;
    integer class_correct;
    time t_start;
    integer argmax_hw;
    integer argmax_gold;
    reg signed [DW-1:0] got;
    reg signed [DW-1:0] exp;
    reg signed [DW-1:0] best_hw;
    reg signed [DW-1:0] best_gold;

    always #5 clk = ~clk;

    fcnn_top dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .x_in(x_in),
        .x_valid(x_valid),
        .logits(logits),
        .done(done),
        .busy(busy)
    );

    task check_sample;
        input integer s;
        begin
            input_base = s * L1_IN;
            output_base = s * L3_OUT;
            errors = 0;
            argmax_hw = 0;
            argmax_gold = 0;
            got = logits[0 +: DW];
            exp = expected[output_base];
            best_hw = got;
            best_gold = exp;

            for (k = 0; k < L3_OUT; k = k + 1) begin
                got = logits[k*DW +: DW];
                exp = expected[output_base + k];
                if (got !== exp) begin
                    $display("  MISMATCH sample %0d logit %0d: hw=%0d golden=%0d",
                             s, k, got, exp);
                    errors = errors + 1;
                end
                if (got > best_hw) begin
                    best_hw = got;
                    argmax_hw = k;
                end
                if (exp > best_gold) begin
                    best_gold = exp;
                    argmax_gold = k;
                end
            end

            if (argmax_hw != argmax_gold)
                $display("  ARGMAX sample %0d: hw=%0d golden=%0d",
                         s, argmax_hw, argmax_gold);

            total_errors = total_errors + errors;
            if (labels[s] === argmax_hw)
                class_correct = class_correct + 1;
            $display("TRIAL %0d: bit-exact %0d/%0d = %0.2f%%, class correct %0d/%0d = %0.2f%%",
                     s, L3_OUT - errors, L3_OUT,
                     100.0 * (L3_OUT - errors) / L3_OUT,
                     class_correct, s + 1, 100.0 * class_correct / (s + 1));

            if (errors == 0)
                $display("PASS sample %0d: hardware matches golden model (label %0d, prediction %0d)",
                         s, labels[s], argmax_hw);
            else
                $display("FAIL sample %0d: %0d logit mismatches", s, errors);

            if ((errors != 0) || (argmax_hw != argmax_gold))
                $fatal(1, "test failed on sample %0d", s);
        end
    endtask

    initial begin
        $readmemh("test_inputs.mem", inputs);
        $readmemh("test_expected.mem", expected);
        $readmemh("test_labels.mem", labels);

        $display("FCNN testbench: %0d samples, %0d inputs, %0d logits",
                 NUM_SAMPLES, L1_IN, L3_OUT);
        total_errors = 0;
        class_correct = 0;

        repeat (4) @(negedge clk);
        rst = 1'b0;
        @(negedge clk);

        for (sample = 0; sample < NUM_SAMPLES; sample = sample + 1) begin
            // Start pulse.
            @(negedge clk);
            t_start = $time;
            start = 1'b1;
            x_valid = 1'b0;
            @(negedge clk);
            start = 1'b0;

            // Stream the 784 quantised pixels.
            input_base = sample * L1_IN;
            for (k = 0; k < L1_IN; k = k + 1) begin
                x_in = inputs[input_base + k];
                x_valid = 1'b1;
                @(negedge clk);
            end
            x_valid = 1'b0;

            // Wait for the output pulse and compare.
            @(posedge done);
            $display("  latency sample %0d: %0d ns (%0d clocks)",
                     sample, $time - t_start, ($time - t_start) / 10);
            @(negedge clk);
            check_sample(sample);

            // Let the sequencer settle in S_DONE before the next start.
            repeat (2) @(negedge clk);
        end

        $display("FINAL FC NN: bit-exact %0d/%0d = %0.2f%%, class accuracy %0d/%0d = %0.2f%%",
                 NUM_SAMPLES * L3_OUT - total_errors, NUM_SAMPLES * L3_OUT,
                 100.0 * (NUM_SAMPLES * L3_OUT - total_errors) / (NUM_SAMPLES * L3_OUT),
                 class_correct, NUM_SAMPLES, 100.0 * class_correct / NUM_SAMPLES);
        $display("All %0d samples passed.", NUM_SAMPLES);
        $finish;
    end

    initial begin
        #10_000_000;
        $fatal(1, "timeout waiting for the network");
    end

endmodule
