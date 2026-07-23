set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} [get_ports clk]

set_property PACKAGE_PIN V17 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]

set_property PACKAGE_PIN V16 [get_ports {duty_sw[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_sw[0]}]

set_property PACKAGE_PIN W16 [get_ports {duty_sw[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_sw[1]}]

set_property PACKAGE_PIN W17 [get_ports {duty_sw[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_sw[2]}]

set_property PACKAGE_PIN W15 [get_ports {duty_sw[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_sw[3]}]

set_property PACKAGE_PIN U16 [get_ports led0]
set_property IOSTANDARD LVCMOS33 [get_ports led0]

set_property PACKAGE_PIN J1 [get_ports pwm_out]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_out]

set_property PACKAGE_PIN L2 [get_ports {duty_debug[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_debug[0]}]

set_property PACKAGE_PIN J2 [get_ports {duty_debug[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_debug[1]}]

set_property PACKAGE_PIN G2 [get_ports {duty_debug[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_debug[2]}]

set_property PACKAGE_PIN H1 [get_ports {duty_debug[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {duty_debug[3]}]

set_property PACKAGE_PIN K2 [get_ports hi_debug]
set_property IOSTANDARD LVCMOS33 [get_ports hi_debug]

set_property PACKAGE_PIN H2 [get_ports lo_debug]
set_property IOSTANDARD LVCMOS33 [get_ports lo_debug]