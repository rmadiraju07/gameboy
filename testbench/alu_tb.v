
`timescale 1ns/1ps

module alu_tb;

    reg [7:0] a;
    reg [7:0] b;
    reg [3:0] op;
    reg carry_in;

    wire [7:0] result;
    wire Z, N, H, C;

    integer tests_passed;
    integer tests_failed;

    alu uut (
        .a(a),
        .b(b),
        .op(op),
        .carry_in(carry_in),
        .result(result),
        .zero(Z),
        .subtract(N),
        .half_carry(H),
        .carry(C)
    );

    task check_result;
        input [7:0] expected_result;
        input expected_Z;
        input expected_N;
        input expected_H;
        input expected_C;
        begin
            #10;

            if (result !== expected_result ||
                Z !== expected_Z ||
                N !== expected_N ||
                H !== expected_H ||
                C !== expected_C) begin

                $display("FAIL: op=%b A=%h B=%h Cin=%b",
                         op, a, b, carry_in);
                $display("Expected: result=%h Z=%b N=%b H=%b C=%b",
                         expected_result, expected_Z, expected_N,
                         expected_H, expected_C);
                $display("Got:      result=%h Z=%b N=%b H=%b C=%b",
                         result, Z, N, H, C);

                tests_failed = tests_failed + 1;
            end
            else begin
                $display("PASS: op=%b A=%h B=%h result=%h",
                         op, a, b, result);
                tests_passed = tests_passed + 1;
            end
        end
    endtask

    initial begin
        tests_passed = 0;
        tests_failed = 0;

        // ADD: 5 + 3 = 8
        a = 8'h05; b = 8'h03; op = 4'b0000; carry_in = 0;
        check_result(8'h08, 0, 0, 0, 0);

        // ADD: FF + 1 = 00
        a = 8'hFF; b = 8'h01; op = 4'b0000; carry_in = 0;
        check_result(8'h00, 1, 0, 1, 1);

        // ADD: 0F + 1 = 10
        a = 8'h0F; b = 8'h01; op = 4'b0000; carry_in = 0;
        check_result(8'h10, 0, 0, 1, 0);

        // ADC: 5 + 3 + 1 = 9
        a = 8'h05; b = 8'h03; op = 4'b0001; carry_in = 1;
        check_result(8'h09, 0, 0, 0, 0);

        // SUB: 5 - 3 = 2
        a = 8'h05; b = 8'h03; op = 4'b0010; carry_in = 0;
        check_result(8'h02, 0, 1, 0, 0);

        // SBC: 5 - 3 - 1 = 1
        a = 8'h05; b = 8'h03; op = 4'b0011; carry_in = 1;
        check_result(8'h01, 0, 1, 0, 0);

        // AND: 0F & 03 = 03
        a = 8'h0F; b = 8'h03; op = 4'b0100; carry_in = 0;
        check_result(8'h03, 0, 0, 1, 0);

        // XOR: 0F ^ 03 = 0C
        a = 8'h0F; b = 8'h03; op = 4'b0101; carry_in = 0;
        check_result(8'h0C, 0, 0, 0, 0);

        // OR: 08 | 03 = 0B
        a = 8'h08; b = 8'h03; op = 4'b0110; carry_in = 0;
        check_result(8'h0B, 0, 0, 0, 0);

        // CP: compare 5 with 3 (flags from 5 - 3)
        a = 8'h05; b = 8'h03; op = 4'b0111; carry_in = 0;
        check_result(8'h02, 0, 1, 0, 0);

        $display("--------------------------------");
        $display("Tests passed: %0d", tests_passed);
        $display("Tests failed: %0d", tests_failed);
        $display("--------------------------------");

        if (tests_failed != 0)
            $fatal(1, "ALU testbench failed");

        $finish;
    end

endmodule