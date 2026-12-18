module logic_smoke (
    input  wire A,
    input  wire B,

    output wire Y_AND,
    output wire Y_OR,
    output wire Y_XOR,
    output wire Y_NOT
);

    assign Y_AND = A & B;
    assign Y_OR  = A | B;
    assign Y_XOR = A ^ B;
    assign Y_NOT = ~A;

endmodule
