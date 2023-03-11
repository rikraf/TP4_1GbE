#connect_debug_port dbg_hub/clk [get_nets u_ila_1_clk_100]


#connect_debug_port dbg_hub/clk [get_nets u_ila_1_gtwiz_userclk_rx_usrclk2_out]

#create_generated_clock -name design_1_i/timepix4_command_out_0/inst/half_clk_reg_0 -source [get_pins design_1_i/clk_wiz/inst/mmcme4_adv_inst/CLKOUT1] -divide_by 2 [get_pins design_1_i/timepix4_command_out_0/inst/half_clk_reg/Q]
#set_input_delay -clock [get_clocks SC_CLK_OUT_P] -clock_fall -min -add_delay 10.000 [get_ports SC_DATA_OUT_N]
#set_input_delay -clock [get_clocks SC_CLK_OUT_P] -clock_fall -max -add_delay 40.000 [get_ports SC_DATA_OUT_N]
#set_input_delay -clock [get_clocks SC_CLK_OUT_P] -clock_fall -min -add_delay 10.000 [get_ports SC_DATA_OUT_P]
#set_input_delay -clock [get_clocks SC_CLK_OUT_P] -clock_fall -max -add_delay 40.000 [get_ports SC_DATA_OUT_P]
#create_clock -period 50.000 -name VIRTUAL_design_1_i/timepix4_command_out_0/inst/half_clk_reg_0 -waveform {0.000 25.000}
#set_output_delay -clock [get_clocks VIRTUAL_design_1_i/timepix4_command_out_0/inst/half_clk_reg_0] -min -add_delay -10.000 [get_ports SC_data_in_N]
#set_output_delay -clock [get_clocks VIRTUAL_design_1_i/timepix4_command_out_0/inst/half_clk_reg_0] -max -add_delay 10.000 [get_ports SC_data_in_N]
#set_output_delay -clock [get_clocks VIRTUAL_design_1_i/timepix4_command_out_0/inst/half_clk_reg_0] -min -add_delay -10.000 [get_ports SC_data_in_P]
#set_output_delay -clock [get_clocks VIRTUAL_design_1_i/timepix4_command_out_0/inst/half_clk_reg_0] -max -add_delay 10.000 [get_ports SC_data_in_P]
#create_generated_clock -name SC_clk_in -source [get_pins design_1_i/timepix4_command_out_0/inst/half_clk_reg/Q] -multiply_by 1 [get_ports SC_clk_in_P]
#set_output_delay -clock SC_clk_in -clock_fall -max 47.000 [get_ports SC_data_in_P]
#set_output_delay -clock SC_clk_in -clock_fall -min 3.000 [get_ports SC_data_in_P]



#connect_debug_port dbg_hub/clk [get_nets u_ila_0_gtwiz_userclk_rx_usrclk2_out]

create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list design_1_i/simple_RX_0/inst/aurora_64b66b_0_multi_gt_i/ultrascale_rx_userclk/gtwiz_userclk_rx_usrclk2_out]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 2 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {design_1_i/rx_header_out[0]} {design_1_i/rx_header_out[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe1]
set_property port_width 64 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list {design_1_i/simple_RX_0_rx_data_out[0]} {design_1_i/simple_RX_0_rx_data_out[1]} {design_1_i/simple_RX_0_rx_data_out[2]} {design_1_i/simple_RX_0_rx_data_out[3]} {design_1_i/simple_RX_0_rx_data_out[4]} {design_1_i/simple_RX_0_rx_data_out[5]} {design_1_i/simple_RX_0_rx_data_out[6]} {design_1_i/simple_RX_0_rx_data_out[7]} {design_1_i/simple_RX_0_rx_data_out[8]} {design_1_i/simple_RX_0_rx_data_out[9]} {design_1_i/simple_RX_0_rx_data_out[10]} {design_1_i/simple_RX_0_rx_data_out[11]} {design_1_i/simple_RX_0_rx_data_out[12]} {design_1_i/simple_RX_0_rx_data_out[13]} {design_1_i/simple_RX_0_rx_data_out[14]} {design_1_i/simple_RX_0_rx_data_out[15]} {design_1_i/simple_RX_0_rx_data_out[16]} {design_1_i/simple_RX_0_rx_data_out[17]} {design_1_i/simple_RX_0_rx_data_out[18]} {design_1_i/simple_RX_0_rx_data_out[19]} {design_1_i/simple_RX_0_rx_data_out[20]} {design_1_i/simple_RX_0_rx_data_out[21]} {design_1_i/simple_RX_0_rx_data_out[22]} {design_1_i/simple_RX_0_rx_data_out[23]} {design_1_i/simple_RX_0_rx_data_out[24]} {design_1_i/simple_RX_0_rx_data_out[25]} {design_1_i/simple_RX_0_rx_data_out[26]} {design_1_i/simple_RX_0_rx_data_out[27]} {design_1_i/simple_RX_0_rx_data_out[28]} {design_1_i/simple_RX_0_rx_data_out[29]} {design_1_i/simple_RX_0_rx_data_out[30]} {design_1_i/simple_RX_0_rx_data_out[31]} {design_1_i/simple_RX_0_rx_data_out[32]} {design_1_i/simple_RX_0_rx_data_out[33]} {design_1_i/simple_RX_0_rx_data_out[34]} {design_1_i/simple_RX_0_rx_data_out[35]} {design_1_i/simple_RX_0_rx_data_out[36]} {design_1_i/simple_RX_0_rx_data_out[37]} {design_1_i/simple_RX_0_rx_data_out[38]} {design_1_i/simple_RX_0_rx_data_out[39]} {design_1_i/simple_RX_0_rx_data_out[40]} {design_1_i/simple_RX_0_rx_data_out[41]} {design_1_i/simple_RX_0_rx_data_out[42]} {design_1_i/simple_RX_0_rx_data_out[43]} {design_1_i/simple_RX_0_rx_data_out[44]} {design_1_i/simple_RX_0_rx_data_out[45]} {design_1_i/simple_RX_0_rx_data_out[46]} {design_1_i/simple_RX_0_rx_data_out[47]} {design_1_i/simple_RX_0_rx_data_out[48]} {design_1_i/simple_RX_0_rx_data_out[49]} {design_1_i/simple_RX_0_rx_data_out[50]} {design_1_i/simple_RX_0_rx_data_out[51]} {design_1_i/simple_RX_0_rx_data_out[52]} {design_1_i/simple_RX_0_rx_data_out[53]} {design_1_i/simple_RX_0_rx_data_out[54]} {design_1_i/simple_RX_0_rx_data_out[55]} {design_1_i/simple_RX_0_rx_data_out[56]} {design_1_i/simple_RX_0_rx_data_out[57]} {design_1_i/simple_RX_0_rx_data_out[58]} {design_1_i/simple_RX_0_rx_data_out[59]} {design_1_i/simple_RX_0_rx_data_out[60]} {design_1_i/simple_RX_0_rx_data_out[61]} {design_1_i/simple_RX_0_rx_data_out[62]} {design_1_i/simple_RX_0_rx_data_out[63]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe2]
set_property port_width 1 [get_debug_ports u_ila_0/probe2]
connect_debug_port u_ila_0/probe2 [get_nets [list design_1_i/rx_header_valid]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe3]
set_property port_width 1 [get_debug_ports u_ila_0/probe3]
connect_debug_port u_ila_0/probe3 [get_nets [list design_1_i/simple_RX_0/inst/rxgearboxslip]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe4]
set_property port_width 1 [get_debug_ports u_ila_0/probe4]
connect_debug_port u_ila_0/probe4 [get_nets [list design_1_i/simple_RX_0_rx_data_valid]]
create_debug_core u_ila_1 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_1]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_1]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_1]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_1]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_1]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_1]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_1]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_1]
set_property port_width 1 [get_debug_ports u_ila_1/clk]
connect_debug_port u_ila_1/clk [get_nets [list design_1_i/simple_RX_1/inst/aurora_64b66b_0_multi_gt_i/ultrascale_rx_userclk/gtwiz_userclk_rx_usrclk2_out]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe0]
set_property port_width 64 [get_debug_ports u_ila_1/probe0]
connect_debug_port u_ila_1/probe0 [get_nets [list {design_1_i/simple_RX_1_rx_data_out[0]} {design_1_i/simple_RX_1_rx_data_out[1]} {design_1_i/simple_RX_1_rx_data_out[2]} {design_1_i/simple_RX_1_rx_data_out[3]} {design_1_i/simple_RX_1_rx_data_out[4]} {design_1_i/simple_RX_1_rx_data_out[5]} {design_1_i/simple_RX_1_rx_data_out[6]} {design_1_i/simple_RX_1_rx_data_out[7]} {design_1_i/simple_RX_1_rx_data_out[8]} {design_1_i/simple_RX_1_rx_data_out[9]} {design_1_i/simple_RX_1_rx_data_out[10]} {design_1_i/simple_RX_1_rx_data_out[11]} {design_1_i/simple_RX_1_rx_data_out[12]} {design_1_i/simple_RX_1_rx_data_out[13]} {design_1_i/simple_RX_1_rx_data_out[14]} {design_1_i/simple_RX_1_rx_data_out[15]} {design_1_i/simple_RX_1_rx_data_out[16]} {design_1_i/simple_RX_1_rx_data_out[17]} {design_1_i/simple_RX_1_rx_data_out[18]} {design_1_i/simple_RX_1_rx_data_out[19]} {design_1_i/simple_RX_1_rx_data_out[20]} {design_1_i/simple_RX_1_rx_data_out[21]} {design_1_i/simple_RX_1_rx_data_out[22]} {design_1_i/simple_RX_1_rx_data_out[23]} {design_1_i/simple_RX_1_rx_data_out[24]} {design_1_i/simple_RX_1_rx_data_out[25]} {design_1_i/simple_RX_1_rx_data_out[26]} {design_1_i/simple_RX_1_rx_data_out[27]} {design_1_i/simple_RX_1_rx_data_out[28]} {design_1_i/simple_RX_1_rx_data_out[29]} {design_1_i/simple_RX_1_rx_data_out[30]} {design_1_i/simple_RX_1_rx_data_out[31]} {design_1_i/simple_RX_1_rx_data_out[32]} {design_1_i/simple_RX_1_rx_data_out[33]} {design_1_i/simple_RX_1_rx_data_out[34]} {design_1_i/simple_RX_1_rx_data_out[35]} {design_1_i/simple_RX_1_rx_data_out[36]} {design_1_i/simple_RX_1_rx_data_out[37]} {design_1_i/simple_RX_1_rx_data_out[38]} {design_1_i/simple_RX_1_rx_data_out[39]} {design_1_i/simple_RX_1_rx_data_out[40]} {design_1_i/simple_RX_1_rx_data_out[41]} {design_1_i/simple_RX_1_rx_data_out[42]} {design_1_i/simple_RX_1_rx_data_out[43]} {design_1_i/simple_RX_1_rx_data_out[44]} {design_1_i/simple_RX_1_rx_data_out[45]} {design_1_i/simple_RX_1_rx_data_out[46]} {design_1_i/simple_RX_1_rx_data_out[47]} {design_1_i/simple_RX_1_rx_data_out[48]} {design_1_i/simple_RX_1_rx_data_out[49]} {design_1_i/simple_RX_1_rx_data_out[50]} {design_1_i/simple_RX_1_rx_data_out[51]} {design_1_i/simple_RX_1_rx_data_out[52]} {design_1_i/simple_RX_1_rx_data_out[53]} {design_1_i/simple_RX_1_rx_data_out[54]} {design_1_i/simple_RX_1_rx_data_out[55]} {design_1_i/simple_RX_1_rx_data_out[56]} {design_1_i/simple_RX_1_rx_data_out[57]} {design_1_i/simple_RX_1_rx_data_out[58]} {design_1_i/simple_RX_1_rx_data_out[59]} {design_1_i/simple_RX_1_rx_data_out[60]} {design_1_i/simple_RX_1_rx_data_out[61]} {design_1_i/simple_RX_1_rx_data_out[62]} {design_1_i/simple_RX_1_rx_data_out[63]}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe1]
set_property port_width 1 [get_debug_ports u_ila_1/probe1]
connect_debug_port u_ila_1/probe1 [get_nets [list design_1_i/simple_RX_1_rx_data_valid]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
#connect_debug_port dbg_hub/clk [get_nets u_ila_1_gtwiz_userclk_rx_usrclk2_out]
connect_debug_port dbg_hub/clk [get_nets [list design_1_i/simple_RX_0/inst/aurora_64b66b_0_multi_gt_i/ultrascale_rx_userclk/gtwiz_userclk_rx_usrclk2_out]]
