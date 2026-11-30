`timescale 1ns / 1ps

module axi_gpio_glue #(
    parameter integer DW = 16
) (
    input  wire clk,
    input  wire rst,
    input  wire [31:0] ctrl_i,
    input  wire done,
    input  wire busy,
    output wire [31:0] status_o,
    output wire [DW-1:0] x_out,
    output wire start,
    output wire x_valid
);

    wire start_toggle;
    wire valid_toggle;
    reg  start_d;
    reg  valid_d;
    reg  done_latched;

    assign start_toggle = ctrl_i[17];
    assign valid_toggle = ctrl_i[16];
    assign x_out = ctrl_i[DW-1:0];
    assign start = start_toggle ^ start_d;
    assign x_valid = valid_toggle ^ valid_d;
    assign status_o = {30'b0, busy, done_latched};

    always @(posedge clk) begin
        if (rst) begin
            start_d <= 1'b0;
            valid_d <= 1'b0;
            done_latched <= 1'b0;
        end else begin
            start_d <= start_toggle;
            valid_d <= valid_toggle;

            if (start_toggle ^ start_d)
                done_latched <= 1'b0;
            else if (done)
                done_latched <= 1'b1;
        end
    end

endmodule
