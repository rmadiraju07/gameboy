`timescale 1ns/1ps

module alu_tb;
    reg [7:0] a;
    reg [7:0] b;
    reg [3:0] op;
    reg carry_in;

    wire [7:0] result;
    wire Z, N, H, C;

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

    initial begin
        $monitor("Time=%0t | a=%0d, b=%0d -> result=%0d | Z=%b N=%b H=%b C=%b", 
                 $time, a, b, result, Z, N, H, C);
        op = 3'b000; 

        // Test 1 — Normal addition: 5 + 3 = 8
        a = 8'd5;
        b = 8'd3;
        #10;
        if (result !== 8'd8 || Z !== 0 || N !== 0 || H !== 0 || C !== 0)
            $display("FAIL Test 1: Expected result=8, Z=0, N=0, H=0, C=0");

        // Test 2 — Addition overflow: 255 + 1 = 0
        a = 8'd255;
        b = 8'd1;
        #10;
        if (result !== 8'd0 || Z !== 1 || N !== 0 || H !== 1 || C !== 1)
            $display("FAIL Test 2: Expected result=0, Z=1, N=0, H=1, C=1");

        // Test 3 — Half-carry: 15 + 1 = 16
        a = 8'd15;
        b = 8'd1;
        #10;
        if (result !== 8'd16 || Z !== 0 || N !== 0 || H !== 1 || C !== 0)
            $display("FAIL Test 3: Expected result=16, Z=0, N=0, H=1, C=0");

        #10;
        $finish;
    end

endmodule
