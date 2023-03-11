`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// A simple receiver for the Timepix4, with just the GTY, the block sync state machine, and the descrambler
// RR Jan 9, 2023
//////////////////////////////////////////////////////////////////////////////////

 module simple_RX(
 
     input init_clk,
     input gty_reset,
     input rx_polarity,
     //input reset_rx,
     input block_sync_reset_in,

     //input pma_init,
     // Clock Signals
     input reference_clk_p,
     input reference_clk_n,
     output gt_cplllock,
 
     // Serial I/O
     input rx_p,
     input rx_n,
     
     output gt_powergood,
     output blocksync_out,
     input pass_control_chars,
     
     output rxusrclk_out,
     output [63:0] rx_data_out,
     output rx_data_valid,
     output [1:0] rx_header_out,
     output rx_header_valid,
     input refclk_in,
     output refclk_out
    );
    //Set this to 1 for the top, 0 for the bot.  We'll instantiate a different
    // gty_block in each, and we'll bring the refclk out of the TOP module and into the BOT module
    //  because that's the way the PCB is built
    parameter TOP = 1;
    wire refclk;
   generate
      if (TOP == 1) begin: GTY_BUF_TOP

    //Ultrascale ref clk buffer 
         IBUFDS_GTE4 IBUFDS_GTE4_refclk1 
          (
            .I     (reference_clk_p),
            .IB    (reference_clk_n),
            .CEB   (1'b0),
            .O     (refclk),
            .ODIV2 ()
          );
       end else begin: NO_GTY_BUF_BOT
         assign refclk = refclk_in;
      end
   endgenerate

wire [63:0] tied_to_ground_vec_i = 64'h0;
wire [63:0] gty_data;
wire gty_data_valid;
wire [1:0] gty_header;
wire gty_header_valid;
wire rxgearboxslip;


gty_block  #(.TOP(TOP))aurora_64b66b_0_multi_gt_i
 (
         //---------------------------------------------------------------------
         //gtwix reset module interface ports starts
         //---------------------------------------------------------------------
         .gtwiz_reset_all_in                       (1'b0),     //(GTXRESET_IN),

         .gtwiz_reset_clk_freerun_in               (init_clk   ),

         .gtwiz_reset_tx_pll_and_datapath_in       (gty_reset),//(1'b0),

         .gtwiz_reset_tx_datapath_in               (1'b0),

         .gtwiz_reset_rx_pll_and_datapath_in       (gty_reset),
         .gtwiz_reset_rx_datapath_in               (gty_reset),
         .gtwiz_reset_rx_data_good_in              (1'b1),

         .gtwiz_reset_rx_cdr_stable_out            (),
         .gtwiz_reset_tx_done_out                  (),
         .gtwiz_reset_rx_done_out                  (),
         //---------------------------------------------------------------------
         //gtwix reset module interface ports ends
         //---------------------------------------------------------------------

         .fabric_pcs_reset                     (),
         .bufg_gt_clr_out                      (),// connect to clk_locked of clock module
         .gtwiz_userclk_tx_active_out          (),// connect to mmcm not locked of clock module
         .userclk_rx_active_out                (),


         .gt0_gtrefclk0_in                 (refclk),// connect to same as GT common ref clock

         .gt_cplllock                              (gt_cplllock),

         //-------------------------- Channel - DRP Ports  --------------------------
         .gt0_drpaddr                  (),
         .gt0_drp_clk_in               (init_clk),
         .gt0_drpdi                    (),
         .gt0_drpdo                    (),
         .gt0_drpen                    (1'b0),
         .gt0_drprdy                   (),
         .gt0_drpwe                    (),
    //----------------------------- Loopback Ports -----------------------------
    //------------------- RX Initialization and Reset Ports --------------------
         .gt0_rxusrclk_out                 (rxusrclk_out), //(rxrecclk_to_fabric_i),
         .gt0_rxusrclk2_out                (),//(keep it open --> rxusrclk2_out),//(rxrecclk_to_fabric_i),
    //---------------- Transmit Ports - FPGA TX Interface Ports ----------------
         .gt0_txusrclk_in                 (user_clk),//Tieing off with RX clocking for Simplex RX
         .gt0_txusrclk2_in                (user_clk),//Tieing off with RX clocking for Simplex RX
    //----------------------------- Loopback Ports -----------------------------
         .gt_loopback                             (1'b0),

         .gt_rxpolarity                    (rx_polarity),
         .gt0_rxdata_out                   (gty_data),
         //---------------------- Receive Ports - RX AFE Ports ----------------------
         .gt0_gthrxn_in                    (rx_n),
         .gt0_gthrxp_in                    (rx_p),
         //------------- Receive Ports - RX Fabric Output Control Ports -------------
         .gt0_rxoutclk_out                 (rxrecclk_from_gtx_i),
         //-------------------- Receive Ports - RX Gearbox Ports --------------------
         .gt0_rxdatavalid_out              (gty_data_valid),
         .gt0_rxheader_out                 (gty_header),
         .gt0_rxheadervalid_out            (gty_header_valid),
         //------------------- Receive Ports - RX Gearbox Ports  --------------------
         .gt0_rxgearboxslip_in             (rxgearboxslip),
        //----------- Receive Ports - RX Initialization and Reset Ports ------------
         .gt_gtrxreset                 (gty_reset),
        //------------ Receive Ports -RX Initialization and Reset Ports ------------
         .gt_rxresetdone                (rx_resetdone_j),
        //------------------- TX Initialization and Reset Ports --------------------
         .gt_gttxreset                 (gty_reset),

        //.gt0_txuserrdy_in                 (1'b0),//
        //------------ Transmit Ports - 64b66b and 64b67b Gearbox Ports ------------
         .gt0_txheader_in                  (2'b0),
        //---------------- Transmit Ports - TX Data Path interface -----------------
           .gt0_txdata_in                  (64'h0),
        //-------------- Transmit Ports - TX Driver and OOB signaling --------------
          .gt0_gthtxn_out                  (),
          .gt0_gthtxp_out                  (),
        //--------- Transmit Ports - TX Fabric Clock Output Control Ports ----------
          .gt0_txoutclk_out                (),
          .gt0_txoutclkfabric_out          (),
          .gt0_txoutclkpcs_out             (),
        //------------------- Transmit Ports - TX Gearbox Ports --------------------
          .gt0_txsequence_in               (7'b0),
        //----------------------- Receive Ports - CDR Ports ------------------------
         .gt0_rxcdrovrden_in               (1'b0),

        // transceiver port list is not enabled. below ports are at their default.
         .gt_rxbufstatus                  (),
         .gt_rxpmareset                   (tied_to_ground_vec_i[0:0]),
         .gt_rxrate                       (tied_to_ground_vec_i[2 :0]),
         .gt_txpmareset                   (tied_to_ground_vec_i[0:0]),
         .gt_txpcsreset                   (tied_to_ground_vec_i[0:0]),
         .gt_rxpcsreset                   (tied_to_ground_vec_i[0:0]), //MAS
         .gt_rxbufreset                   (tied_to_ground_vec_i[0:0]),
         .gt_rxpmaresetdone               (),
         .gt_txprbssel                    (tied_to_ground_vec_i[3 :0]),
         .gt_rxprbssel                    (tied_to_ground_vec_i[3 :0]),
         .gt_txprbsforceerr               (tied_to_ground_vec_i[0:0]),
         .gt_rxprbserr                    (),
         .gt_rxprbscntreset               (tied_to_ground_vec_i[0:0]),
         .gt_dmonitorout                  (),
         .gt_txbufstatus                  (int_gt_txbufstatus),
        //------------------------ RX Margin Analysis Ports ------------------------
         .gt_eyescandataerror             (),
         .gt_eyescanreset                 (tied_to_ground_vec_i[0:0]),
         .gt_eyescantrigger               (tied_to_ground_vec_i[0:0]),
        //------------------- Receive Ports - RX Equalizer Ports -------------------
         .gt_rxcdrhold                    (tied_to_ground_vec_i[0:0]),
         .gt_rxdfelpmreset                (tied_to_ground_vec_i[0:0]),
         .gt_rxlpmen                      (tied_to_ground_vec_i[0:0]), 
        //---------------------- TX Configurable Driver Ports ----------------------
         .gt_txpostcursor                 (tied_to_ground_vec_i[4 :0]),
 
         .gt_txdiffctrl                   ({1{5'b01000}}),
         .gt_txprecursor                  (tied_to_ground_vec_i[4 :0]),
        //--------------- Transmit Ports - TX Polarity Control Ports ---------------
         .gt_txpolarity                   (tied_to_ground_vec_i[0:0]),
         .gt_txinhibit                    (tied_to_ground_vec_i[0:0]),
         .gt_pcsrsvdin                    (tied_to_ground_vec_i[15:0]),
    //----------- GT POWERGOOD STATUS Port -----------
          .gt_powergood                   (gt_powergood),

        //----------- Transmit Ports - TX Initialization and Reset Ports -----------
          .gt_txresetdone             ()

 );

//Regsiter all the outputs with 3 stages of flops, as done in aurora_64b66b_0_wrapper.v
reg [63:0] gty_data_d1; 
reg [63:0] gty_data_d2; 
reg [63:0] gty_data_d3; 
reg gty_data_valid_d1;
reg gty_data_valid_d2;
reg gty_data_valid_d3;
reg [1:0] gty_header_d1;
reg [1:0] gty_header_d2;
reg [1:0] gty_header_d3;
reg gty_header_valid_d1;
reg gty_header_valid_d2;
reg gty_header_valid_d3;
always @(posedge rxusrclk_out)//always @(posedge rxrecclk_to_fabric_i)//
    begin
        gty_data_d1 <= gty_data;
        gty_data_valid_d1 <= gty_data_valid;
        gty_header_d1 <= gty_header;
        gty_header_valid_d1 <= gty_header_valid;
        gty_data_d3 <= gty_data_d2;
        gty_data_valid_d3 <= gty_data_valid_d2;
        gty_header_d3 <= gty_header_d2;
        gty_header_valid_d3 <= gty_header_valid_d2;
        if(gty_data_valid_d1) begin
            gty_data_d2 <= gty_data_d1;
            gty_data_valid_d2 <=  1'b1;
        end
        else gty_data_valid_d2     <= 1'b0;
        if (gty_header_valid_d1) begin
            gty_header_d2 <= gty_header_d1;
            gty_header_valid_d2 <= 1'b1;
        end
        else gty_header_valid_d2 <= 1'b0;
    end
    
    

//A synchronizer for the reset signal
wire block_sync_reset_in_sync;
cdc_sync
   # (
      .c_cdc_type    (1),  // 0 Pulse synchronizer, 1 level synchronizer 2 level synchronizer with ACK
      .c_flop_input  (0),  // 1 Adds one flop stage to the input prmry_in signal
      .c_reset_state (0),  // 1 Reset needed for sync flops
      .c_single_bit  (1),  // 1 single bit input.
      .c_mtbf_stages (2)   // Number of sync stages needed
     )   block_sync_reset_sync
     (
       .prmry_aclk      (1'b0                               ),
       .prmry_rst_n     (1'b1                               ),
       .prmry_in        (block_sync_reset_in),
       .prmry_vect_in   (32'd0                                ),
       .scndry_aclk     (rxusrclk_out                       ),//(rxrecclk_to_fabric_i ),
       .scndry_rst_n    (1'b1                               ),
       .prmry_ack       (),
       .scndry_out      (block_sync_reset_in_sync),
       .scndry_vect_out ()
      );

//The block sync state machine.  This uses the gearboxslip control to align the headers
parameter SH_CNT_MAX = 16'd64;  //This is set to 60,000 in the more modern aurora core
parameter SH_INVALID_CNT_MAX = 16'd16;  
block_sync_sm #
     (
       .SH_CNT_MAX              (SH_CNT_MAX             ),
       .SH_INVALID_CNT_MAX      (SH_INVALID_CNT_MAX     )
     )
       block_sync_sm_gtx0_i
     (
       // User Interface
       .BLOCKSYNC_OUT           (blocksync_out),
       .RXGEARBOXSLIP_OUT       (rxgearboxslip),
       .RXHEADER_IN             (gty_header_d3),
       .RXHEADERVALID_IN        (gty_header_valid_d3),

       // System Interface
       .USER_CLK                (rxusrclk_out),  //(rxrecclk_to_fabric_i)//
       .SYSTEM_RESET            (block_sync_reset_in_sync)  //this gets sync'ed to local clock in SM
     );
 
 
descrambler_tpx4 DESCRAM
     (
        // User Interface
        .SCRAMBLED_DATA_IN      (gty_data_d3),
        .UNSCRAMBLED_DATA_OUT   (rx_data_out),
        .DATA_VALID_IN          (gty_data_valid_d3),

        // System Interface
        .USER_CLK               (rxusrclk_out),//(rxrecclk_to_fabric_i),//
        .SYSTEM_RESET           (block_sync_reset_in_sync)
     );
 
 //A synchronizer for the pass_control_chars signal
 wire pass_control_chars_sync;
 cdc_sync
   # (
      .c_cdc_type    (1),  // 0 Pulse synchronizer, 1 level synchronizer 2 level synchronizer with ACK
      .c_flop_input  (0),  // 1 Adds one flop stage to the input prmry_in signal
      .c_reset_state (0),  // 1 Reset needed for sync flops
      .c_single_bit  (1),  // 1 single bit input.
      .c_mtbf_stages (2)   // Number of sync stages needed
     )   pass_cc_sync
     (
       .prmry_aclk      (1'b0                               ),
       .prmry_rst_n     (1'b1                               ),
       .prmry_in        (pass_control_chars),
       .prmry_vect_in   (32'd0                                ),
       .scndry_aclk     (rxusrclk_out                       ),//(rxrecclk_to_fabric_i ),
       .scndry_rst_n    (1'b1                               ),
       .prmry_ack       (),
       .scndry_out      (pass_control_chars_sync),
       .scndry_vect_out ()
      );
      
 assign   rx_data_valid = pass_control_chars_sync ? gty_data_valid_d3 : (gty_data_valid_d3 && (gty_header_d3 == 2'b10));
 assign rx_header_valid = gty_header_valid_d3;
 assign rx_header_out = gty_header_d3;
 assign refclk_out = refclk;
endmodule
