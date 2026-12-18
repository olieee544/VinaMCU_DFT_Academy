###############################################################################
# Created by write_sdc
###############################################################################
current_design day01_comb_logic
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name virtual_clk -period 20.0000 
set_input_delay 2.0000 -clock [get_clocks {virtual_clk}] -add_delay [get_ports {A}]
set_input_delay 2.0000 -clock [get_clocks {virtual_clk}] -add_delay [get_ports {B}]
set_input_delay 2.0000 -clock [get_clocks {virtual_clk}] -add_delay [get_ports {C}]
set_input_delay 2.0000 -clock [get_clocks {virtual_clk}] -add_delay [get_ports {D}]
set_input_delay 2.0000 -clock [get_clocks {virtual_clk}] -add_delay [get_ports {E}]
set_output_delay 2.0000 -clock [get_clocks {virtual_clk}] -add_delay [get_ports {Y}]
###############################################################################
# Environment
###############################################################################
set_load -pin_load 0.0200 [get_ports {Y}]
set_input_transition 0.1500 [get_ports {A}]
set_input_transition 0.1500 [get_ports {B}]
set_input_transition 0.1500 [get_ports {C}]
set_input_transition 0.1500 [get_ports {D}]
set_input_transition 0.1500 [get_ports {E}]
###############################################################################
# Design Rules
###############################################################################
