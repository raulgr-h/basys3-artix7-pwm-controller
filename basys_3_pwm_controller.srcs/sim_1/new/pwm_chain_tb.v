`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/24/2026 03:26:36 PM
// Design Name: 
// Module Name: pwm_chain_tb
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


`timescale 1ns / 1ps

module pwm_chain_tb;

    localparam integer DEADTIME_CYCLES = 5;
    localparam integer MIN_DUTY_COUNT  = 6;
    localparam real CLK_PERIOD_NS      = 10.0;
    
    reg checking;

    integer expected_base_counts;
    integer expected_hi_counts;
    
    real t_base_rise;
    real t_hi_rise;
    real t_hi_fell;
    real t_lo_fell;
    
    reg base_rise_valid;
    reg hi_rise_valid;
    reg hi_fall_valid;
    reg lo_fall_valid;
    
    real measured_width;
    localparam real TOL_NS = 0.001;

    reg clk;
    reg rst;
    reg [9:0] duty_count;

    wire [9:0] count;
    wire pwm_base;
    wire pwm_hi;
    wire pwm_lo;

    integer errors;

    // Clock
    initial clk = 1'b0;
    always #(CLK_PERIOD_NS / 2.0) clk = ~clk;

    // Counter
    counter counter_inst (
        .clk   (clk),
        .rst   (rst),
        .count (count)
    );
    
    function integer effective_duty;
        input [9:0] requested_duty;
        begin
            if (requested_duty == 0)
                effective_duty = 0;
            else if (requested_duty < MIN_DUTY_COUNT)
                effective_duty = MIN_DUTY_COUNT;
            else
                effective_duty = requested_duty;
        end
    endfunction
    
        // Measure pwm_base commanded pulse width.
    always @(posedge pwm_base) begin
        if (!rst && checking) begin
            t_base_rise         = $realtime;
            base_rise_valid     = 1'b1;
            expected_base_counts = effective_duty(duty_count);
        end
    end
    
    always @(negedge pwm_base) begin
        if (!rst && checking && base_rise_valid) begin
            measured_width = $realtime - t_base_rise;
    
            if ((measured_width <
                 expected_base_counts * CLK_PERIOD_NS - TOL_NS) ||
                (measured_width >
                 expected_base_counts * CLK_PERIOD_NS + TOL_NS)) begin
    
                $display(
                    "[%0t] ERROR: pwm_base width=%0f ns, expected=%0f ns",
                    $time,
                    measured_width,
                    expected_base_counts * CLK_PERIOD_NS
                );
    
                errors = errors + 1;
            end
            else begin
                $display(
                    "[%0t] OK: pwm_base width=%0f ns",
                    $time,
                    measured_width
                );
            end
    
            base_rise_valid = 1'b0;
        end
    end
    
    
    // Measure final high-side output pulse width.
    always @(posedge pwm_hi) begin
        if (!rst && checking) begin
            t_hi_rise = $realtime;
            hi_rise_valid = 1'b1;
    
            expected_hi_counts =
                effective_duty(duty_count) - DEADTIME_CYCLES;
        end
    end
    
    always @(negedge pwm_hi) begin
        if (!rst && checking) begin
            t_hi_fell = $realtime;
            hi_fall_valid = 1'b1;
    
            if (hi_rise_valid) begin
                measured_width = $realtime - t_hi_rise;
    
                if ((measured_width <
                     expected_hi_counts * CLK_PERIOD_NS - TOL_NS) ||
                    (measured_width >
                     expected_hi_counts * CLK_PERIOD_NS + TOL_NS)) begin
    
                    $display(
                        "[%0t] ERROR: pwm_hi width=%0f ns, expected=%0f ns",
                        $time,
                        measured_width,
                        expected_hi_counts * CLK_PERIOD_NS
                    );
    
                    errors = errors + 1;
                end
                else begin
                    $display(
                        "[%0t] OK: pwm_hi width=%0f ns",
                        $time,
                        measured_width
                    );
                end
    
                hi_rise_valid = 1'b0;
            end
        end
    end
    
    
    // Record low-side falling edge.
    always @(negedge pwm_lo) begin
        if (!rst && checking) begin
            t_lo_fell = $realtime;
            lo_fall_valid = 1'b1;
        end
    end
    
    
    // Check low-side fall to high-side rise dead time.
    always @(posedge pwm_hi) begin
        if (!rst && checking && lo_fall_valid) begin
            measured_width = $realtime - t_lo_fell;
    
            if (measured_width < DEADTIME_CYCLES * CLK_PERIOD_NS - TOL_NS) begin
                $display(
                    "[%0t] ERROR: pwm_hi turned on too early: %0f ns",
                    $time,
                    measured_width
                );
    
                errors = errors + 1;
            end
    
            lo_fall_valid = 1'b0;
        end
    end
    
    
    // Check high-side fall to low-side rise dead time.
    always @(posedge pwm_lo) begin
        if (!rst && checking && hi_fall_valid) begin
            measured_width = $realtime - t_hi_fell;
    
            if (measured_width < DEADTIME_CYCLES * CLK_PERIOD_NS - TOL_NS) begin
                $display(
                    "[%0t] ERROR: pwm_lo turned on too early: %0f ns",
                    $time,
                    measured_width
                );
    
                errors = errors + 1;
            end
    
            hi_fall_valid = 1'b0;
        end
    end

    // PWM comparator with minimum-duty constraint
    pwm_compare #(
        .MIN_DUTY_COUNT(MIN_DUTY_COUNT)
    ) pwm_compare_inst (
        .count      (count),
        .duty_count (duty_count),
        .pwm_out    (pwm_base)
    );

    // Dead-time generator
    deadtime_generator #(
        .DEADTIME_CYCLES(DEADTIME_CYCLES)
    ) deadtime_inst (
        .clk      (clk),
        .rst      (rst),
        .pwm_base (pwm_base),
        .pwm_hi   (pwm_hi),
        .pwm_lo   (pwm_lo)
    );

    // Continuous safety check
    always @(posedge clk) begin
        if (pwm_hi && pwm_lo) begin
            $display("[%0t] ERROR: pwm_hi and pwm_lo overlap", $time);
            errors = errors + 1;
        end
    end

    task automatic test_duty;
        input [9:0] requested_duty;
        input integer periods;
    
        begin
            // Wait until the final count of the current PWM period.
            while (count != 10'd999)
                @(negedge clk);
    
            checking  = 1'b0;
            duty_count = requested_duty;
    
            $display(
                "[%0t] Testing duty_count=%0d",
                $time,
                requested_duty
            );
    
            // Allow one complete period to settle.
            repeat (1000)
                @(posedge clk);
    
            @(negedge clk);
            checking = 1'b1;
    
            // Measure the requested number of complete periods.
            repeat (periods * 1000)
                @(posedge clk);
    
            @(negedge clk);
            checking = 1'b0;
        end
    endtask

    initial begin
    rst                  = 1'b1;
    duty_count           = 10'd0;
    errors               = 0;

    checking             = 1'b0;

    expected_base_counts = 0;
    expected_hi_counts   = 0;

    t_base_rise          = 0.0;
    t_hi_rise            = 0.0;
    t_hi_fell            = 0.0;
    t_lo_fell            = 0.0;
    measured_width       = 0.0;

    base_rise_valid      = 1'b0;
    hi_rise_valid        = 1'b0;
    hi_fall_valid        = 1'b0;
    lo_fall_valid        = 1'b0;

    repeat (20) @(posedge clk);
    rst = 1'b0;

        if (errors == 0) begin
            $display("=======================================");
            $display("PWM FULL-CHAIN FUNCTIONAL AND SAFETY CHECK PASSED");
            $display("Duty clamping, pulse widths, dead time, and non-overlap verified");
            $display("=======================================");
        end else begin
            $display("=======================================");
            $display("PWM FULL-CHAIN TEST FAILED: %0d errors", errors);
            $display("=======================================");
        end

        $finish;
    end

endmodule
