`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: deadtime_generator
// Description: Converts a single base PWM signal into two complementary
//              gate-drive signals (pwm_hi / pwm_lo) with a configurable
//              dead-time inserted on every turn-ON transition. Turn-OFF
//              transitions are always immediate so the two outputs can
//              never be asserted high at the same time (no shoot-through).
//
//              Timing (DEADTIME_CYCLES = N clk cycles):
//
//              pwm_base   ______/‾‾‾‾‾‾‾‾‾‾‾\____________/‾‾‾‾‾
//              pwm_lo     ‾‾‾‾‾‾\____________/‾‾‾N‾‾‾‾‾‾‾\_____
//              pwm_hi     ______________/‾‾‾N‾‾\________________
//
// Reset:       pwm_hi and pwm_lo both driven low during reset (safe state).
//////////////////////////////////////////////////////////////////////////////////

module deadtime_generator #(
    parameter integer DEADTIME_CYCLES = 5   // 5 cycles @ 100 MHz = 50 ns
)(
    input  wire clk,
    input  wire rst,
    input  wire pwm_base,   // base PWM in (from pwm_compare)
    output reg  pwm_hi,     // high-side gate drive out
    output reg  pwm_lo      // low-side gate drive out
);

    // Registered copy of pwm_base to detect edges synchronously
    reg pwm_base_d;

    // Dead-time countdown counter. Width sized to hold DEADTIME_CYCLES.
    localparam integer CNT_WIDTH = $clog2(DEADTIME_CYCLES + 1);
    reg [CNT_WIDTH-1:0] dt_count;

    // Simple state machine:
    //  - counting_hi: pwm_base just rose, pwm_lo already forced low,
    //                 waiting to assert pwm_hi
    //  - counting_lo: pwm_base just fell, pwm_hi already forced low,
    //                 waiting to assert pwm_lo
    reg counting_hi;
    reg counting_lo;

    always @(posedge clk) begin
        if (rst) begin
            pwm_base_d  <= 1'b0;
            pwm_hi      <= 1'b0;
            pwm_lo      <= 1'b0;
            dt_count    <= {CNT_WIDTH{1'b0}};
            counting_hi <= 1'b0;
            counting_lo <= 1'b0;
        end else begin
            pwm_base_d <= pwm_base;

            // ---- Rising edge on pwm_base: begin hi-side dead time ----
            if (pwm_base && !pwm_base_d) begin
                pwm_lo      <= 1'b0;              // turn-off is immediate
                counting_lo <= 1'b0;
                counting_hi <= 1'b1;
                dt_count    <= {CNT_WIDTH{1'b0}};
            end
            // ---- Falling edge on pwm_base: begin lo-side dead time ----
            else if (!pwm_base && pwm_base_d) begin
                pwm_hi      <= 1'b0;              // turn-off is immediate
                counting_hi <= 1'b0;
                counting_lo <= 1'b1;
                dt_count    <= {CNT_WIDTH{1'b0}};
            end
            // ---- Counting toward hi-side turn-on ----
            else if (counting_hi) begin
                if (dt_count == DEADTIME_CYCLES - 1) begin
                    pwm_hi      <= 1'b1;
                    counting_hi <= 1'b0;
                end else begin
                    dt_count <= dt_count + 1'b1;
                end
            end
            // ---- Counting toward lo-side turn-on ----
            else if (counting_lo) begin
                if (dt_count == DEADTIME_CYCLES - 1) begin
                    pwm_lo      <= 1'b1;
                    counting_lo <= 1'b0;
                end else begin
                    dt_count <= dt_count + 1'b1;
                end
            end
        end
    end

endmodule