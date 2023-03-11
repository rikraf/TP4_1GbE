`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:30:59 01/27/2014 
// Design Name: 
// Module Name:    shutter_control 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
/*
This module implements the timepix shutter control.  Two RAMs are provided to store
sequential values of the wait time (16b), open time(16b), and rate(4b).  The RAMs are loaded
by resetting the ram address, then writing seqential values to the selected RAM
0	wait RAM
1	open RAM
2	rate RAM
3	unused
RAM address is incremented after the rate RAM data is written.  End of a sequence is indicated
by setting the "open" value to 0.
Following a trigger, either a single shutter is executed, or a series, depending on the mode setting.
This module also provides the 100MHz system clock to the IF boards.
All inputs must be sync'ed to clk, except ext_trigger_in
Rewrite this for TP3, to greatly simplify the code
*/
//////////////////////////////////////////////////////////////////////////////////
module shutter_control_TP4(
  input clk,
  input ext_trigger_in,
  input reset_ram_addr,
  input [1:0] ram_select,
	input ram_write,
  input [31:0] ram_data,
  output trigger_out, //This is sync'ed to clock
  output shutter,
  input [7:0] mode
);

  //Detect rising edge of ram_write
  reg ram_write_d = 0;
  wire ram_write_pulse = ram_write && !ram_write_d;
  wire write_wait = ram_write_pulse && (ram_select == 2'b00);
  wire write_open = ram_write_pulse && (ram_select == 2'b01);
  
  
  
  //Put in two rams, with a common write bus
  reg [9:0] ram_address = 0;
  (*KEEP = "TRUE"*) wire [9:0] debug_ram_address = ram_address;
  wire [31:0] wait_data;
  (*KEEP = "TRUE"*) wire [31:0] debug_wait_data = wait_data;
  (*KEEP = "TRUE"*) wire debug_write_wait = write_wait;
  
  RAM_1kx32 RAM_wait (
    .clka(clk), // input clka
    .ena(1'b1),
    .wea(write_wait), // input [0 : 0] wea
    .addra(ram_address), // input [9 : 0] addra
    .dina(ram_data), // input [31 : 0] dina
    .douta(wait_data) // output [31 : 0] douta
  );
  
  wire [31:0] open_data;
  RAM_1kx32 RAM_open (
    .clka(clk), // input clka
    .ena(1'b1),
    .wea(write_open), // input [0 : 0] wea
    .addra(ram_address), // input [9 : 0] addra
    .dina(ram_data), // input [31 : 0] dina
    .douta(open_data) // output [31 : 0] douta
  );
  
  
  //A register for the shutter
  reg shutter_reg;
  wire open_shutter;
  wire close_shutter;
  //make a delayed version and a rising-edge pulse
  reg shutter_d;
  
  //Two counters, one for the wait time and one for the open time
  reg [31:0] wait_counter = 0;
  reg [31:0] open_counter = 0;
  
  //open the shutter (set to 1) when the wait_counter = wait time, close it
  //  when the open counter = open time
  assign open_shutter = (wait_counter == wait_data);
  assign close_shutter = (open_counter == open_data);
  (*KEEP = "TRUE"*) wire debug_open_shutter = open_shutter;
  (*KEEP = "TRUE"*) wire debug_close_shutter = close_shutter;
  //The open and wait times are set in units of 100ns
  reg [3:0] tp3_tick;
  wire tick_enable = (tp3_tick == 4'd9);
  
  //Some bits from the mode word
  //Set to one to use the ext trigger, else system will trigger on soft trigger
  wire ext_trigger_enable = mode[0];
  wire soft_trigger = mode[1];
  wire force_shutter_high = mode[3];
  
  //sync to the clock
  wire ext_trigger_sync;
  
  sync_input S0(
      .data_in(ext_trigger_in),
      .clk(clk),
      .data_out(ext_trigger_sync)
      );
  wire trigger = ext_trigger_enable ? ext_trigger_sync : soft_trigger;
  reg trigger_d;
  //Trigger the system on the rising edge
  wire trigger_pulse = trigger && !trigger_d;
  
  //busy will set at the beginning of a sequence, and reset at the end
  reg busy = 0;
  
  //delay the shuuter_close by one cycle to avoid problems with short wait time
  reg close_shutter_d = 0;
  
  //Increment the write address on the falling edge of write_ram, or after the shutter closes
  wire increment_ram_address = busy ? (!close_shutter  && close_shutter_d)  : write_open;
  (*KEEP = "TRUE"*) wire debug_increment_ram_address = increment_ram_address;
  
  //Inputs to the count_clk ODDR
  reg count_clk_rising = 1;
  reg count_clk_falling = 0;
  reg count_clk_enable;
  
  //Detect falling edge of busy, and delay a few cycles, to reset ram address
  reg [3:0]busy_d;
  wire reset_ram_addr_after_cycle = busy_d[3] && !busy_d[2];
  always @ (posedge clk) begin
    busy_d <= {busy_d[2:0], busy};
    trigger_d <= trigger;
    ram_write_d <= ram_write;
    shutter_d <= shutter_reg;
    close_shutter_d <= close_shutter;
    if (reset_ram_addr || reset_ram_addr_after_cycle) begin 
      ram_address <= 0;
      tp3_tick <= 0;
      wait_counter <= 0;
      open_counter <= 0;
      shutter_reg <= 0;
      busy <= 0;
      busy_d <= 4'h0;
    end
    else begin 
      if (increment_ram_address) ram_address <= ram_address + 1;
      if (trigger_pulse) begin
        tp3_tick <= 0;
        wait_counter <= 1;
        open_counter <= 0;
        busy <= 1;
      end
      else if (close_shutter_d && (open_data == 16'h0)) begin
        busy <= 0;
      end
      else if (busy) begin
        if (open_shutter) begin
          shutter_reg <= 1;
          wait_counter <= 0;
          open_counter <= 1;
        end
        else if (|wait_counter && tick_enable) wait_counter <= wait_counter + 1;
        //if (close_shutter_d) begin
          if (close_shutter) begin
            shutter_reg <= 0;
            open_counter <= 0;
            wait_counter <= 1;
          end
          else if (|open_counter && tick_enable) open_counter <= open_counter + 1;
        end

      if (tp3_tick == 4'd9) begin
        tp3_tick <= 0;
      end
      else begin
        tp3_tick <= tp3_tick + 1;
      end
    end
  end
  
  assign shutter = force_shutter_high || shutter_reg;
  assign trigger_out = trigger;
  endmodule
