set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]


set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property CONFIG_MODE SPIx4 [current_design]
set_property BITSTREAM.CONFIG.SPI_32BIT_ADDR YES [current_design]



create_clock -period 6.250 -name GT_REFCLK_P -waveform {0.000 3.125} [get_ports GT_REFCLK_P]
create_clock -period 25.000 -name SC_CLK_OUT_P -waveform {0.000 12.500} [get_ports SC_CLK_OUT_P]



