# Virtual reference clock: 20 ns
create_clock -name VCLK -period 20.0

# External input arrival time
set_input_delay -clock VCLK -max 2.0 [get_ports {A B}]
set_input_delay -clock VCLK -min 0.0 [get_ports {A B}]

# External output timing requirements
set_output_delay -clock VCLK -max 2.0 [get_ports {Y_AND Y_OR Y_XOR Y_NOT}]
set_output_delay -clock VCLK -min 0.0 [get_ports {Y_AND Y_OR Y_XOR Y_NOT}]

# Initial external load/transition assumptions
set_input_transition 0.1 [get_ports {A B}]
set_load 0.01 [get_ports {Y_AND Y_OR Y_XOR Y_NOT}]
