`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/29/2019 04:26:57 PM
// Design Name: 
// Module Name: mux4by8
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


module mux4by8(
    input clk,
    input [1:0] sel,
    input [3:0] in0,
    input [3:0] in1,
    input [3:0] in2,
    input [3:0] in3,
    input [3:0] in4,
    input [3:0] in5,
    input [3:0] in6,
    input [3:0] in7,
    output reg[7:0] data_out
    );
   
      always @(posedge clk)
      case (sel)
         2'b00: data_out <= {in7[0], in6[0], in5[0], in4[0], in3[0], in2[0], in1[0], in0[0]};
         2'b01: data_out <= {in7[1], in6[1], in5[1], in4[1], in3[1], in2[1], in1[1], in0[1]};
         2'b10: data_out <= {in7[2], in6[2], in5[2], in4[2], in3[2], in2[2], in1[2], in0[2]};
         2'b11: data_out <= {in7[3], in6[3], in5[3], in4[3], in3[3], in2[3], in1[3], in0[3]};
      endcase
					
 
    
endmodule
