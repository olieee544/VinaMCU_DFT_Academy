`timescale 1ns/1ps
module tb;
reg A,B,C,D,E; wire Y; integer i; reg expected;
day01_comb_logic dut(A,B,C,D,E,Y);
initial begin
$dumpfile("day01.vcd"); $dumpvars(0,tb);
for(i=0;i<32;i=i+1) begin
{A,B,C,D,E}=i; #10;
expected=(((A&&B)!=(C||D))&&E);
if(Y!==expected) $fatal(1,"Mismatch vector %d",i);
end
$display("PASS 32/32"); $finish;
end
endmodule
