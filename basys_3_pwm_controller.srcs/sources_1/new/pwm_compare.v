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


module pwm_compare(
    input wire [9:0]    count,
    input wire [9:0]    duty_count,
    output wire         pwm_out
    );

assign pwm_out = (count < duty_count);

endmodule