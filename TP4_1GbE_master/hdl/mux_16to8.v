`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/08/2020 06:07:42 PM
// Design Name: 
// Module Name: mux_16to8
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module mux_16to8(
    input [15:0] din,
    output [7:0] dout,
    input sel
    );
    
     assign  dout = sel ? din[15:8] : din[7:0]; 
    
endmodule
