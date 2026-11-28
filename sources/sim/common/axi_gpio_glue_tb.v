`timescale 1ns / 1ps

module axi_gpio_glue_tb;
    localparam integer TRIALS = 8;

    reg clk = 0;
    reg rst = 1;
    reg [31:0] ctrl = 0;
    reg done = 0;
    reg busy = 0;

    wire [31:0] status;
    wire [15:0] x_out;
    wire start;
    wire x_valid;

    integer trial;
    integer passed_checks;
    integer total_checks;
    integer failed_checks;

    axi_gpio_glue dut (
        .clk(clk),
        .rst(rst),
        .ctrl_i(ctrl),
        .done(done),
        .busy(busy),
        .status_o(status),
        .x_out(x_out),
        .start(start),
        .x_valid(x_valid)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [127:0] name;
        begin
            total_checks = total_checks + 1;
            if (condition)
                passed_checks = passed_checks + 1;
            else begin
                failed_checks = failed_checks + 1;
                $display("  FAIL %0s", name);
            end
        end
    endtask

    initial begin
        #20 rst = 0;
        #10;

        passed_checks = 0;
        total_checks = 0;
        failed_checks = 0;

        for (trial = 0; trial < TRIALS; trial = trial + 1) begin
            done = 0;
            busy = trial[0];
            ctrl = {14'd0, 1'b1, trial[0], trial[15:0]};
            #2;
            check(x_out === trial[15:0], "x_out payload");
            check(status[1] === trial[0], "busy status");
            #10;
            done = 1;
            #10;
            done = 0;
            #10;
            check(status[0] === 1'b1, "done latch");
            ctrl = {14'd0, 1'b0, trial[0], trial[15:0]};
            #10;
            check(status[0] === 1'b0, "start clears done");

            $display("TRIAL no-NN %0d: %0d/%0d checks = %0.2f%%",
                     trial + 1, passed_checks, total_checks,
                     100.0 * passed_checks / total_checks);
        end

        $display("FINAL no-NN glue: %0d/%0d checks = %0.2f%%",
                 passed_checks, total_checks, 100.0 * passed_checks / total_checks);
        if (failed_checks != 0)
            $fatal(1, "glue logic self-check failed");
        $finish;
    end
endmodule
