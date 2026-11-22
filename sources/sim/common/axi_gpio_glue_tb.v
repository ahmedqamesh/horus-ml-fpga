`timescale 1ns / 1ps

module axi_gpio_glue_tb;
    reg clk = 0;
    reg rst = 1;
    reg [31:0] ctrl = 0;
    reg done = 0;
    reg busy = 0;

    wire [31:0] status;
    wire [15:0] x_out;
    wire start;
    wire x_valid;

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

    initial begin
        #20 rst = 0;
        #10;

        if (status[0] !== 1'b0) $fatal(1, "DONE must be clear after reset");
        if (status[1] !== 1'b0) $fatal(1, "BUSY must be clear after reset");

        busy = 1;
        #10;
        if (status[0] !== 1'b0) $fatal(1, "BUSY must not set the DONE bit");
        if (status[1] !== 1'b1) $fatal(1, "BUSY must be bit 1");

        done = 1;
        #10;
        done = 0;
        #10;
        if (status[0] !== 1'b1) $fatal(1, "DONE must latch until the next start");
        if (status[1] !== 1'b1) $fatal(1, "BUSY must remain bit 1");

        ctrl[17] = 1;
        #10;
        if (status[0] !== 1'b0) $fatal(1, "START must clear the latched DONE bit");
        if (start !== 1'b0) $fatal(1, "START pulse must be one clock wide");

        ctrl[16] = 1;
        #2;
        if (x_valid !== 1'b1) $fatal(1, "X-valid toggle must produce a pulse");
        #10;
        if (x_valid !== 1'b0) $fatal(1, "X-valid pulse must be one clock wide");

        $display("axi_gpio_glue_tb: PASS");
        $finish;
    end
endmodule
