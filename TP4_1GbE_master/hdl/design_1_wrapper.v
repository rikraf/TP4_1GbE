//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2022.1 (win64) Build 3526262 Mon Apr 18 15:48:16 MDT 2022
//Date        : Fri Mar  3 12:29:24 2023
//Host        : RIXLAB2018 running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (GT_REFCLK_N,
    GT_REFCLK_P,
    IIC_0_scl_io,
    IIC_0_sda_io,
    SC_CLK_OUT_N,
    SC_CLK_OUT_P,
    SC_DATA_OUT_N,
    SC_DATA_OUT_P,
    SC_clk_in_N,
    SC_clk_in_P,
    SC_data_in_N,
    SC_data_in_P,
    T0_sync_N,
    T0_sync_P,
    default_100mhz_clk_clk_n,
    default_100mhz_clk_clk_p,
    digitalpixel_0,
    dummy_port_in,
    mdio_mdc_mdc,
    mdio_mdc_mdio_io,
    pwr_en,
    pwr_good,
    refclk_40_N,
    refclk_40_P,
    reference_clk_n_0,
    reference_clk_p_0,
    reset,
    reset_N,
    reset_P,
    rs232_uart_0_rxd,
    rs232_uart_0_txd,
    rx_n_0,
    rx_n_1,
    rx_p_0,
    rx_p_1,
    sgmii_lvds_rxn,
    sgmii_lvds_rxp,
    sgmii_lvds_txn,
    sgmii_lvds_txp,
    sgmii_phyclk_clk_n,
    sgmii_phyclk_clk_p,
    shutter_N,
    shutter_P,
    test_out,
    test_out_clk_n,
    test_out_clk_p);
  input GT_REFCLK_N;
  input GT_REFCLK_P;
  inout IIC_0_scl_io;
  inout IIC_0_sda_io;
  input SC_CLK_OUT_N;
  input SC_CLK_OUT_P;
  input SC_DATA_OUT_N;
  input SC_DATA_OUT_P;
  output SC_clk_in_N;
  output SC_clk_in_P;
  output SC_data_in_N;
  output SC_data_in_P;
  output T0_sync_N;
  output T0_sync_P;
  input default_100mhz_clk_clk_n;
  input default_100mhz_clk_clk_p;
  output [1:0]digitalpixel_0;
  input dummy_port_in;
  output mdio_mdc_mdc;
  inout mdio_mdc_mdio_io;
  output pwr_en;
  input pwr_good;
  output refclk_40_N;
  output refclk_40_P;
  input reference_clk_n_0;
  input reference_clk_p_0;
  input reset;
  output reset_N;
  output reset_P;
  input rs232_uart_0_rxd;
  output rs232_uart_0_txd;
  input rx_n_0;
  input rx_n_1;
  input rx_p_0;
  input rx_p_1;
  input sgmii_lvds_rxn;
  input sgmii_lvds_rxp;
  output sgmii_lvds_txn;
  output sgmii_lvds_txp;
  input sgmii_phyclk_clk_n;
  input sgmii_phyclk_clk_p;
  output shutter_N;
  output shutter_P;
  output [0:0]test_out;
  input [0:0]test_out_clk_n;
  input [0:0]test_out_clk_p;

  wire GT_REFCLK_N;
  wire GT_REFCLK_P;
  wire IIC_0_scl_i;
  wire IIC_0_scl_io;
  wire IIC_0_scl_o;
  wire IIC_0_scl_t;
  wire IIC_0_sda_i;
  wire IIC_0_sda_io;
  wire IIC_0_sda_o;
  wire IIC_0_sda_t;
  wire SC_CLK_OUT_N;
  wire SC_CLK_OUT_P;
  wire SC_DATA_OUT_N;
  wire SC_DATA_OUT_P;
  wire SC_clk_in_N;
  wire SC_clk_in_P;
  wire SC_data_in_N;
  wire SC_data_in_P;
  wire T0_sync_N;
  wire T0_sync_P;
  wire default_100mhz_clk_clk_n;
  wire default_100mhz_clk_clk_p;
  wire [1:0]digitalpixel_0;
  wire dummy_port_in;
  wire mdio_mdc_mdc;
  wire mdio_mdc_mdio_i;
  wire mdio_mdc_mdio_io;
  wire mdio_mdc_mdio_o;
  wire mdio_mdc_mdio_t;
  wire pwr_en;
  wire pwr_good;
  wire refclk_40_N;
  wire refclk_40_P;
  wire reference_clk_n_0;
  wire reference_clk_p_0;
  wire reset;
  wire reset_N;
  wire reset_P;
  wire rs232_uart_0_rxd;
  wire rs232_uart_0_txd;
  wire rx_n_0;
  wire rx_n_1;
  wire rx_p_0;
  wire rx_p_1;
  wire sgmii_lvds_rxn;
  wire sgmii_lvds_rxp;
  wire sgmii_lvds_txn;
  wire sgmii_lvds_txp;
  wire sgmii_phyclk_clk_n;
  wire sgmii_phyclk_clk_p;
  wire shutter_N;
  wire shutter_P;
  wire [0:0]test_out;
  wire [0:0]test_out_clk_n;
  wire [0:0]test_out_clk_p;

  IOBUF IIC_0_scl_iobuf
       (.I(IIC_0_scl_o),
        .IO(IIC_0_scl_io),
        .O(IIC_0_scl_i),
        .T(IIC_0_scl_t));
  IOBUF IIC_0_sda_iobuf
       (.I(IIC_0_sda_o),
        .IO(IIC_0_sda_io),
        .O(IIC_0_sda_i),
        .T(IIC_0_sda_t));
  design_1 design_1_i
       (.GT_REFCLK_N(GT_REFCLK_N),
        .GT_REFCLK_P(GT_REFCLK_P),
        .IIC_0_scl_i(IIC_0_scl_i),
        .IIC_0_scl_o(IIC_0_scl_o),
        .IIC_0_scl_t(IIC_0_scl_t),
        .IIC_0_sda_i(IIC_0_sda_i),
        .IIC_0_sda_o(IIC_0_sda_o),
        .IIC_0_sda_t(IIC_0_sda_t),
        .SC_CLK_OUT_N(SC_CLK_OUT_N),
        .SC_CLK_OUT_P(SC_CLK_OUT_P),
        .SC_DATA_OUT_N(SC_DATA_OUT_N),
        .SC_DATA_OUT_P(SC_DATA_OUT_P),
        .SC_clk_in_N(SC_clk_in_N),
        .SC_clk_in_P(SC_clk_in_P),
        .SC_data_in_N(SC_data_in_N),
        .SC_data_in_P(SC_data_in_P),
        .T0_sync_N(T0_sync_N),
        .T0_sync_P(T0_sync_P),
        .default_100mhz_clk_clk_n(default_100mhz_clk_clk_n),
        .default_100mhz_clk_clk_p(default_100mhz_clk_clk_p),
        .digitalpixel_0(digitalpixel_0),
        .dummy_port_in(dummy_port_in),
        .mdio_mdc_mdc(mdio_mdc_mdc),
        .mdio_mdc_mdio_i(mdio_mdc_mdio_i),
        .mdio_mdc_mdio_o(mdio_mdc_mdio_o),
        .mdio_mdc_mdio_t(mdio_mdc_mdio_t),
        .pwr_en(pwr_en),
        .pwr_good(pwr_good),
        .refclk_40_N(refclk_40_N),
        .refclk_40_P(refclk_40_P),
        .reference_clk_n_0(reference_clk_n_0),
        .reference_clk_p_0(reference_clk_p_0),
        .reset(reset),
        .reset_N(reset_N),
        .reset_P(reset_P),
        .rs232_uart_0_rxd(rs232_uart_0_rxd),
        .rs232_uart_0_txd(rs232_uart_0_txd),
        .rx_n_0(rx_n_0),
        .rx_n_1(rx_n_1),
        .rx_p_0(rx_p_0),
        .rx_p_1(rx_p_1),
        .sgmii_lvds_rxn(sgmii_lvds_rxn),
        .sgmii_lvds_rxp(sgmii_lvds_rxp),
        .sgmii_lvds_txn(sgmii_lvds_txn),
        .sgmii_lvds_txp(sgmii_lvds_txp),
        .sgmii_phyclk_clk_n(sgmii_phyclk_clk_n),
        .sgmii_phyclk_clk_p(sgmii_phyclk_clk_p),
        .shutter_N(shutter_N),
        .shutter_P(shutter_P),
        .test_out(test_out),
        .test_out_clk_n(test_out_clk_n),
        .test_out_clk_p(test_out_clk_p));
  IOBUF mdio_mdc_mdio_iobuf
       (.I(mdio_mdc_mdio_o),
        .IO(mdio_mdc_mdio_io),
        .O(mdio_mdc_mdio_i),
        .T(mdio_mdc_mdio_t));
endmodule
