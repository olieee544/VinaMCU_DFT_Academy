`timescale 1ns/1ps

module day02_dff(input wire D, CK, output reg Q);
 always @(posedge CK) Q <= D;
endmodule
