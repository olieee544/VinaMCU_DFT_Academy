`timescale 1ns/1ps
module tb;
reg D=0, CK=0; wire Q; reg expected; integer i, checks=0;
day02_dff dut(.D(D),.CK(CK),.Q(Q));
task check; input value; begin if(Q !== value) $fatal(1,"FAIL Q=%b expected=%b",Q,value); checks=checks+1; end endtask
initial begin
`ifdef POST
$dumpfile("postgls.vcd");
`elsif GLS
$dumpfile("gls.vcd");
`else
$dumpfile("day02_rtl.vcd");
`endif
$dumpvars(0,tb); #5;
`ifndef GLS
check(1'bx);
`endif
for(i=0;i<32;i=i+1) begin
 D=(i%3)!=0; #5; CK=1; expected=D; #5; check(expected);
 D=~D; #5; check(expected); CK=0; #5; check(expected); D=~D; #5; check(expected);
end
$display("PASS %0d checks",checks); $finish; end
endmodule
