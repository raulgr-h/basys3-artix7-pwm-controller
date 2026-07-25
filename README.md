# Basys 3 Artix-7 PWM Controller

FPGA-based PWM timing controller implemented in Verilog on a Digilent Basys 3 Artix-7 FPGA using AMD Vivado.

## Current Features

- 100 MHz Basys 3 system clock
- 100 kHz PWM output
- Four-switch duty-cycle control
- Complementary high-side and low-side outputs
- 50 ns dead-time insertion
- Minimum-duty enforcement
- True zero-duty output shutdown
- Synchronous reset
- XDC pin constraints for onboard switches, LED, and Pmod JA
- Self-checking Verilog testbenches
- Hardware verification using Analog Discovery 2 and WaveForms

## Architecture

- `counter.v`: 0-999 PWM period counter
- `pwm_compare.v`: duty-cycle comparator with minimum-duty clamping
- `deadtime_generator.v`: complementary-output generation with configurable turn-on delay
- `top.v`: module integration, duty-switch interface, reset handling, and output inhibit
- `basys3.xdc`: board-level clock, switch, LED, reset, and Pmod constraints

The implemented signal path is:

```text
100 MHz clock
    |
    v
counter
    |
    v
pwm_compare
    |
    v
deadtime_generator
    |
    v
zero-duty output inhibit
    |
    v
hi_debug / lo_debug

## Hardware Verification

The controller was synthesized, implemented, programmed onto the Basys 3, and measured using an Analog Discovery 2.

### Implementation Results

- Target device: `xc7a35tcpg236-1`
- Synthesis: 0 errors, 0 critical warnings, 0 warnings
- Timing constraints met
- WNS: 6.372 ns
- TNS: 0.000 ns
- WHS: 0.251 ns
- THS: 0.000 ns

### Measured PWM Results

- PWM frequency: 100.00 kHz
- PWM period: 10.000 us
- HI-to-LO dead time: 48.984 ns
- LO-to-HI dead time: 50.134 ns
- Lowest hardware-selectable high-side pulse: 0.59016 us
- Zero-duty command forces both external outputs low
- Reset release resumes complementary PWM without visible overlap

### Verification Evidence

- [HI-to-LO transition](docs/images/hardware-verification/HI-LO_Transition.png)
- [LO-to-HI transition](docs/images/hardware-verification/LO-HI_Transition.png)
- [100 kHz mid-duty PWM](docs/images/hardware-verification/100kHz_MidDuty_Complementary_PWM.png)
- [Lowest selectable duty](docs/images/hardware-verification/Lowest_Selectable_Duty_64_Counts.png)
- [Zero-duty shutdown](docs/images/hardware-verification/Zero_Duty_Both_Outputs_Off.png)
- [Reset-release startup](docs/images/hardware-verification/Reset_Release_Startup_25Percent_Duty.png)
- [Implementation timing summary](docs/images/hardware-verification/Design_Timing_Summary.png)