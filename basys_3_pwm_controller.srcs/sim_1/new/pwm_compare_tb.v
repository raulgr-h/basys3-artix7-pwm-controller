`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/24/2026 03:09:20 PM
// Design Name: 
// Module Name: pwm_compare_tb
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

module pwm_compare_tb;

    localparam integer PWM_PERIOD_COUNTS = 1000;
    localparam integer MIN_DUTY_COUNT    = 6;

    reg  [9:0] count;
    reg  [9:0] duty_count;
    wire       pwm_out;

    integer errors;
    integer observed_high_counts;
    integer i;

    pwm_compare #(
        .MIN_DUTY_COUNT(MIN_DUTY_COUNT)
    ) dut (
        .count      (count),
        .duty_count (duty_count),
        .pwm_out    (pwm_out)
    );

    task automatic test_duty;
        input [9:0] requested_duty;
        input integer expected_high_counts;

        begin
            duty_count = requested_duty;
            observed_high_counts = 0;

            // Sweep through one complete 1000-count PWM period.
            for (i = 0; i < PWM_PERIOD_COUNTS; i = i + 1) begin
                count = i;
                #1;

                if (pwm_out)
                    observed_high_counts = observed_high_counts + 1;
            end

            if (observed_high_counts != expected_high_counts) begin
                $display(
                    "ERROR: duty_count=%0d produced %0d high counts; expected %0d",
                    requested_duty,
                    observed_high_counts,
                    expected_high_counts
                );

                errors = errors + 1;
            end
            else begin
                $display(
                    "OK: duty_count=%0d produced %0d high counts",
                    requested_duty,
                    observed_high_counts
                );
            end
        end
    endtask

    initial begin
        count      = 10'd0;
        duty_count = 10'd0;
        errors     = 0;

        #10;

        // Zero must remain fully off.
        test_duty(10'd0,   0);

        // Small nonzero commands must clamp to six counts.
        test_duty(10'd1,   6);
        test_duty(10'd2,   6);
        test_duty(10'd5,   6);

        // Boundary and normal commands.
        test_duty(10'd6,   6);
        test_duty(10'd7,   7);
        test_duty(10'd100, 100);
        test_duty(10'd500, 500);
        test_duty(10'd999, 999);

        if (errors == 0) begin
            $display("========================================");
            $display("ALL PWM COMPARE CONSTRAINT CHECKS PASSED");
            $display("Minimum nonzero duty count = %0d", MIN_DUTY_COUNT);
            $display("========================================");
        end
        else begin
            $display("========================================");
            $display("PWM COMPARE TEST FAILED: %0d error(s)", errors);
            $display("========================================");
        end

        $finish;
    end

endmodule
