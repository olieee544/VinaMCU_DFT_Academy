create_clock -name virtual_clk -period 20
set_input_delay -clock virtual_clk 2 [get_ports {A B C D E}]
set_output_delay -clock virtual_clk 2 [get_ports Y]
set_input_transition 0.15 [get_ports {A B C D E}]
set_load 0.02 [get_ports Y]
