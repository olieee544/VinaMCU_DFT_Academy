`timescale 1ns/1ps

module tb_logic_smoke;

    reg A;
    reg B;

    wire Y_AND;
    wire Y_OR;
    wire Y_XOR;
    wire Y_NOT;

    integer errors;

    logic_smoke dut (
        .A(A),
        .B(B),
        .Y_AND(Y_AND),
        .Y_OR(Y_OR),
        .Y_XOR(Y_XOR),
        .Y_NOT(Y_NOT)
    );

    task check;
        input a;
        input b;
        input [3:0] expected;

        begin
            A = a;
            B = b;

            #10;

            if ({Y_AND, Y_OR, Y_XOR, Y_NOT}
                !== expected) begin

                errors = errors + 1;

                $display(
                    "[FAIL] A=%b B=%b expected=%b actual=%b",
                    A, B, expected,
                    {Y_AND,Y_OR,Y_XOR,Y_NOT}
                );

            end else begin

                $display(
                    "[PASS] A=%b B=%b outputs=%b",
                    A, B,
                    {Y_AND,Y_OR,Y_XOR,Y_NOT}
                );

            end
        end
    endtask

    initial begin

        errors = 0;

        $dumpfile("build/logic_smoke/logic_smoke.vcd");
        $dumpvars(0, tb_logic_smoke);

        check(0, 0, 4'b0001);
        check(0, 1, 4'b0111);
        check(1, 0, 4'b0110);
        check(1, 1, 4'b1100);

        if (errors != 0)
            $fatal(1, "[FAIL] Errors=%0d", errors);

        $display("[PASS] ALL 4 TEST CASES PASSED");

        $finish;

    end

endmodule
