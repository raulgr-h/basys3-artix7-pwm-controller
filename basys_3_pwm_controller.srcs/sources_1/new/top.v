`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/10/2026 05:38:28 PM
// Design Name: 
// Module Name: top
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


module top(
    input   wire        clk,
    input   wire        rst,
    input   wire [3:0]  duty_sw,
    output  wire        pwm_out,
    output  wire        hi_debug,
    output  wire        lo_debug,
    output  wire        led0,
    output  wire [3:0]  duty_debug
    );
    
    wire [9:0] count;
    wire [9:0] duty_count;
    
    
    //assign duty_count = 10'd500;
    assign duty_count = {duty_sw, 6'b000000};
    assign duty_debug = duty_sw;
    assign hi_debug =   pwm_out;
    assign lo_debug =   ~pwm_out;
    
    counter counter_inst(
        .clk    (clk),
        .rst    (rst),
        .count  (count)
    );

    pwm_compare pwm_compare_inst(
        .count      (count),
        .duty_count (duty_count),
        .pwm_out    (pwm_out)
        );
        
    assign led0 = pwm_out;
    
endmodule
