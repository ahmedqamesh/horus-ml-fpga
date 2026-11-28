`timescale 1ns / 1ps

module myproject_tb;
    localparam integer TRIALS = 8;
    localparam integer OUTPUTS = 5;
    localparam integer EXPECTED_CLASS = 3;

    reg clk = 1'b0;
    reg ap_rst = 1'b1;
    reg ap_start = 1'b0;
    reg input_layer_ap_vld = 1'b0;
    reg [207:0] input_layer = {208{1'b0}};

    wire ap_done;
    wire ap_idle;
    wire ap_ready;
    wire [19:0] layer12_out_0;
    wire layer12_out_0_ap_vld;
    wire [19:0] layer12_out_1;
    wire layer12_out_1_ap_vld;
    wire [19:0] layer12_out_2;
    wire layer12_out_2_ap_vld;
    wire [19:0] layer12_out_3;
    wire layer12_out_3_ap_vld;
    wire [19:0] layer12_out_4;
    wire layer12_out_4_ap_vld;

    wire [99:0] logits = {layer12_out_4, layer12_out_3, layer12_out_2, layer12_out_1, layer12_out_0};
    wire [4:0] output_valids = {layer12_out_4_ap_vld, layer12_out_3_ap_vld, layer12_out_2_ap_vld, layer12_out_1_ap_vld, layer12_out_0_ap_vld};

    reg signed [19:0] expected [0:OUTPUTS-1];
    integer trial;
    integer k;
    integer input_errors;
    integer total_input_errors;
    integer handshake_errors;
    integer total_handshake_errors;
    integer class_correct;
    integer argmax_hw;
    integer argmax_gold;
    reg signed [19:0] got;
    reg signed [19:0] exp;
    reg signed [19:0] best_hw;
    reg signed [19:0] best_gold;
    reg ready_seen;
    time t_start;
    integer cycles;

    always #5 clk = ~clk;

    myproject dut (
        .ap_clk(clk),
        .ap_rst(ap_rst),
        .ap_start(ap_start),
        .ap_done(ap_done),
        .ap_idle(ap_idle),
        .ap_ready(ap_ready),
        .input_layer_ap_vld(input_layer_ap_vld),
        .input_layer(input_layer),
        .layer12_out_0(layer12_out_0),
        .layer12_out_0_ap_vld(layer12_out_0_ap_vld),
        .layer12_out_1(layer12_out_1),
        .layer12_out_1_ap_vld(layer12_out_1_ap_vld),
        .layer12_out_2(layer12_out_2),
        .layer12_out_2_ap_vld(layer12_out_2_ap_vld),
        .layer12_out_3(layer12_out_3),
        .layer12_out_3_ap_vld(layer12_out_3_ap_vld),
        .layer12_out_4(layer12_out_4),
        .layer12_out_4_ap_vld(layer12_out_4_ap_vld)
    );

    task check_trial;
        input integer s;
        begin
            input_errors = 0;
            handshake_errors = 0;
            argmax_hw = 0;
            argmax_gold = 0;

            if (ready_seen !== 1'b1)
                handshake_errors = handshake_errors + 1;
            if (ap_done !== 1'b1)
                handshake_errors = handshake_errors + 1;
            if (output_valids !== 5'b11111)
                handshake_errors = handshake_errors + 1;

            got = logits[0 +: 20];
            exp = expected[0];
            best_hw = got;
            best_gold = exp;

            for (k = 0; k < OUTPUTS; k = k + 1) begin
                got = logits[k*20 +: 20];
                exp = expected[k];
                if (got !== exp) begin
                    $display("  MISMATCH trial %0d logit %0d: hw=%0d golden=%0d", s, k, got, exp);
                    input_errors = input_errors + 1;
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

            if (argmax_hw == EXPECTED_CLASS)
                class_correct = class_correct + 1;

            total_input_errors = total_input_errors + input_errors;
            total_handshake_errors = total_handshake_errors + handshake_errors;

            $display("TRIAL %0d: bit-exact %0d/%0d = %0.2f%%, class correct %0d/%0d = %0.2f%%, handshake %0d/3 = %0.2f%%",
                     s + 1, OUTPUTS - input_errors, OUTPUTS,
                     100.0 * (OUTPUTS - input_errors) / OUTPUTS,
                     class_correct, s + 1, 100.0 * class_correct / (s + 1),
                     3 - handshake_errors, 100.0 * (3 - handshake_errors) / 3);

            if ((input_errors != 0) || (handshake_errors != 0) || (argmax_hw != EXPECTED_CLASS))
                $fatal(1, "test failed on trial %0d", s + 1);
        end
    endtask

    initial begin
        expected[0] = 20'hFFB80;
        expected[1] = 20'h002E4;
        expected[2] = 20'hFF910;
        expected[3] = 20'h00650;
        expected[4] = 20'h00180;

        total_input_errors = 0;
        total_handshake_errors = 0;
        class_correct = 0;

        $display("HLS quantization testbench: %0d trials, %0d logits, zero input vector", TRIALS, OUTPUTS);

        repeat (4) @(negedge clk);
        ap_rst = 1'b0;
        repeat (2) @(negedge clk);

        for (trial = 0; trial < TRIALS; trial = trial + 1) begin
            wait (ap_idle === 1'b1);
            @(negedge clk);
            ap_start = 1'b1;
            input_layer_ap_vld = 1'b1;
            input_layer = {208{1'b0}};
            #1;
            ready_seen = ap_ready;
            @(posedge clk);
            t_start = $time;
            @(negedge clk);
            ap_start = 1'b0;
            input_layer_ap_vld = 1'b0;

            wait (ap_done === 1'b1);
            #1;
            cycles = ($time - t_start) / 10;
            $display("  latency trial %0d: %0d ns (%0d clocks)", trial + 1, $time - t_start, cycles);
            check_trial(trial);
            @(negedge clk);
        end

        $display("FINAL HLS quantization: bit-exact %0d/%0d = %0.2f%%, class accuracy %0d/%0d = %0.2f%%, handshake %0d/%0d = %0.2f%%",
                 TRIALS * OUTPUTS - total_input_errors, TRIALS * OUTPUTS,
                 100.0 * (TRIALS * OUTPUTS - total_input_errors) / (TRIALS * OUTPUTS),
                 class_correct, TRIALS, 100.0 * class_correct / TRIALS,
                 TRIALS * 3 - total_handshake_errors, TRIALS * 3,
                 100.0 * (TRIALS * 3 - total_handshake_errors) / (TRIALS * 3));
        $display("All %0d HLS quantization trials passed.", TRIALS);
        $finish;
    end

    initial begin
        #1_000_000;
        $fatal(1, "timeout waiting for the HLS accelerator");
    end
endmodule
