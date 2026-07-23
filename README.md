\# Basys 3 Artix-7 PWM Controller



FPGA-based PWM timing controller implemented in Verilog on a Digilent Basys 3 Artix-7 FPGA using AMD Vivado.



\## Current Features



\- 100 MHz Basys 3 system clock

\- 100 kHz PWM output

\- Four-switch duty-cycle control

\- Complementary high-side and low-side outputs

\- Synchronous reset

\- XDC pin constraints for onboard switches, LED, and Pmod JA

\- Hardware verification using Analog Discovery 2 and WaveForms



\## Architecture



\- `counter.v`: 0-999 PWM period counter

\- `pwm\_compare.v`: combinational duty-cycle comparator

\- `top.v`: module integration and Basys 3 I/O

\- XDC file: board-level pin constraints



\## Verified Results



\- PWM period: approximately 10 us

\- PWM frequency: approximately 100 kHz

\- Output voltage levels: approximately 0 V to 3.3 V

\- Adjustable duty cycle verified across multiple switch settings

\- Complementary PWM outputs verified with two-channel oscilloscope captures



\## Planned Work



\- Dead-time insertion

\- Non-overlap verification

\- Enable and latched fault shutdown

\- Self-checking Verilog testbench

\- Automated verification and documented test procedure

