
## Clock signal (100MHz On-Board Oscillators)
set_property -dict { PACKAGE_PIN W5 IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset Switch (Center Push Button)
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports reset]

## 3-Channel IR Sensors (Routed sequentially through PMOD JA Top Row)
set_property -dict { PACKAGE_PIN A14 IOSTANDARD LVCMOS33 } [get_ports ir_left]   ; # JA Pin 1
set_property -dict { PACKAGE_PIN A16 IOSTANDARD LVCMOS33 } [get_ports ir_mid]    ; # JA Pin 2
set_property -dict { PACKAGE_PIN J1 IOSTANDARD LVCMOS33 } [get_ports ir_right]  ; # JA Pin 3

## Ultrasonic Distance Sensor (Routed through PMOD JB Top Row)
set_property -dict { PACKAGE_PIN A15 IOSTANDARD LVCMOS33 } [get_ports trigger]   ; # JB Pin 1
set_property -dict { PACKAGE_PIN A17 IOSTANDARD LVCMOS33 } [get_ports echo]      ; # JB Pin 2

## Actuators & L298N Drive Controls (PMOD JC Top/Bottom Rows)
set_property -dict { PACKAGE_PIN P17 IOSTANDARD LVCMOS33 } [get_ports ena]       ; # JC Pin 1
set_property -dict { PACKAGE_PIN M18 IOSTANDARD LVCMOS33 } [get_ports in1]       ; # JC Pin 2
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports in2]       ; # JC Pin 3

set_property -dict { PACKAGE_PIN P18 IOSTANDARD LVCMOS33 } [get_ports enb]       ; # JC Pin 7
set_property -dict { PACKAGE_PIN L17 IOSTANDARD LVCMOS33 } [get_ports in3]       ; # JC Pin 8
set_property -dict { PACKAGE_PIN M19 IOSTANDARD LVCMOS33 } [get_ports in4]       ; # JC Pin 9