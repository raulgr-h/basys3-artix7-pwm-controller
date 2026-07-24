`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/10/2026 05:21:44 PM
// Design Name: 
// Module Name: pwm_compare
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module pwm_compare #(
    parameter integer MIN_DUTY_COUNT = 6
)(
    input  wire [9:0] count,
    input  wire [9:0] duty_count,
    output wire       pwm_out
);

    wire [9:0] effective_duty_count;

        assign effective_duty_count =
            (duty_count == 0) ? 10'd0 :
            (duty_count < MIN_DUTY_COUNT) ? MIN_DUTY_COUNT :
                                    duty_count;

        assign pwm_out = (count < effective_duty_count);

endmodule