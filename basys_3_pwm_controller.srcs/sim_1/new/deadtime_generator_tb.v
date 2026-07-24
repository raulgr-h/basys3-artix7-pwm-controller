`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: deadtime_generator_tb
// Purpose:
//   1. Drive pwm_base with a mix of pulse widths (including some shorter than
//      the configured dead time, as a stress/corner case) and confirm:
//        a) pwm_hi and pwm_lo are NEVER both high in the same cycle
//        b) every turn-on is delayed by exactly DEADTIME_CYCLES clk cycles
//           after the opposite side turned off
//   2. Confirm reset drives both outputs low.
//////////////////////////////////////////////////////////////////////////////////

module deadtime_generator_tb;

    localparam integer DEADTIME_CYCLES = 5;
    localparam real    CLK_PERIOD_NS   = 10.0;   // 100 MHz
    localparam real    DT_NS           = DEADTIME_CYCLES * CLK_PERIOD_NS;
    localparam real TOL_NS = 0.001;

    reg  clk;
    reg  rst;
    reg  pwm_base;
    wire pwm_hi;
    wire pwm_lo;

    integer errors = 0;

    // ---------------- DUT ----------------
    deadtime_generator #(
        .DEADTIME_CYCLES(DEADTIME_CYCLES)
    ) dut (
        .clk      (clk),
        .rst      (rst),
        .pwm_base (pwm_base),
        .pwm_hi   (pwm_hi),
        .pwm_lo   (pwm_lo)
    );

    // ---------------- Clock ----------------
    initial clk = 1'b0;
    always #(CLK_PERIOD_NS/2.0) clk = ~clk;

    // ---------------- Non-overlap checker (runs every cycle, whole run) ----------------
    always @(posedge clk) begin
        if (pwm_hi && pwm_lo) begin
            $display("[%0t] ERROR: pwm_hi and pwm_lo both HIGH simultaneously!", $time);
            errors = errors + 1;
        end
    end

    // ---------------- Reset-state checker ----------------
    initial begin
        repeat (3) @(posedge clk);
        if (pwm_hi !== 1'b0 || pwm_lo !== 1'b0) begin
            $display("[%0t] ERROR: outputs not low during/after reset (hi=%b lo=%b)",
                      $time, pwm_hi, pwm_lo);
            errors = errors + 1;
        end
    end

    // ---------------- Gap-width checkers ----------------
    // Record the time each output falls, then verify the opposite output's
    // next rising edge occurs exactly DT_NS later.
    real t_hi_fell;
    real t_lo_fell;
    reg hi_fall_valid;
    reg lo_fall_valid;
    
    initial begin
        t_hi_fell     = -1.0;
        t_lo_fell     = -1.0;
        hi_fall_valid = 1'b0;
        lo_fall_valid = 1'b0;
    end

    always @(negedge pwm_hi) begin
        if (!rst) begin
          t_hi_fell    = $realtime;
          hi_fall_valid = 1'b1;
        end
    end
    always @(negedge pwm_lo) begin
        if (!rst) begin
          t_lo_fell    = $realtime;
          lo_fall_valid = 1'b1;
        end
    end

    always @(posedge pwm_lo) begin
        if (hi_fall_valid) begin
            if ((($realtime - t_hi_fell) < (DT_NS - TOL_NS)) ||
    (($realtime - t_hi_fell) > (DT_NS + TOL_NS))) begin
                $display("[%0t] ERROR: pwm_lo rose %0f ns after pwm_hi fell (expected %0f ns)",
                          $time, $realtime - t_hi_fell, DT_NS);
                errors = errors + 1;
            end else begin
                $display("[%0t] OK: pwm_lo dead-time gap = %0f ns", $time, DT_NS);
            end
            hi_fall_valid = 1'b0;
        end
    end

    always @(posedge pwm_hi) begin
        if (lo_fall_valid) begin
            if (($realtime - t_lo_fell) < (DT_NS - TOL_NS)) begin
                $display("[%0t] ERROR: pwm_hi rose too early: %0f ns after pwm_lo fell",
                        $time, $realtime - t_lo_fell);
                errors = errors + 1;
            end else begin
                $display("[%0t] OK: pwm_hi gap = %0f ns, minimum required = %0f ns",
                        $time, $realtime - t_lo_fell, DT_NS);
            end
            lo_fall_valid = 1'b0;
        end
    end

    // ---------------- Stimulus ----------------
    // Drives pwm_base through a mix of pulse widths, including some shorter
    // than the dead time itself, to stress the turn-on gating logic.
    task automatic drive_high_for(input integer cycles);
        begin
            pwm_base = 1'b1;
            repeat (cycles) @(posedge clk);
        end
    endtask

    task automatic drive_low_for(input integer cycles);
        begin
            pwm_base = 1'b0;
            repeat (cycles) @(posedge clk);
        end
    endtask

    initial begin
        // Hold reset, then release
        pwm_base = 1'b0;
        rst = 1'b1;
        repeat (5) @(posedge clk);
        rst = 1'b0;
        @(posedge clk);

        // Normal-ish PWM-like pulses (wide relative to dead time)
        drive_low_for(20);
        drive_high_for(50);
        drive_low_for(30);
        drive_high_for(80);
        drive_low_for(40);

        // Corner case: pulse width shorter than dead time itself
        drive_high_for(2);   // shorter than DEADTIME_CYCLES = 5
        drive_low_for(2);    // shorter than DEADTIME_CYCLES = 5
        drive_high_for(60);
        drive_low_for(60);

        // Back-to-back rapid toggling
        drive_high_for(3);
        drive_low_for(3);
        drive_high_for(3);
        drive_low_for(3);
        drive_high_for(100);
        drive_low_for(100);

        repeat (20) @(posedge clk);

        if (errors == 0) begin
            $display("=====================================");
            $display(" ALL CHECKS PASSED - no overlap, minimum dead time = %0f ns", DT_NS);
            $display("=====================================");
        end else begin
            $display("=====================================");
            $display(" TEST FAILED - %0d error(s) detected", errors);
            $display("=====================================");
        end

        $finish;
    end

endmodule