`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/03/2020 09:58:16 PM
// Design Name: 
// Module Name: comp_32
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


module comp_32(
    input clk,
    input [31:0] din0,
    input [31:0] din1,
    output reg dout
    );
    
   reg temp0;
   reg temp1; 
   reg temp2;
   reg temp3;
   reg temp4;
   reg temp5;
   always @ (posedge clk) begin
    temp0 <= (din0[7:0] == din1[7:0]);    
    temp1 <= (din0[15:8] == din1[15:8]);
    temp2 <= (din0[23:16] == din1[23:16]);
    temp3 <= (din0[31:24] == din1[31:24]);
    temp4 <= temp0 && temp1;
    temp5 <= temp2 && temp3;
    dout <= temp4 && temp5;
end
endmodule
