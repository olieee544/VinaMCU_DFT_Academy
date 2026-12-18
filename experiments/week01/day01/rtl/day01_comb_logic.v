module day01_comb_logic(input A,B,C,D,E, output Y);
wire N1,N2,N3;
assign N1=A&B;
assign N2=C|D;
assign N3=N1^N2;
assign Y=N3&E;
endmodule
