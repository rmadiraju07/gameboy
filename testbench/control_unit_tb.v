
`timescale 1ns/1ps

module control_unit_tb;

    reg clk;
    reg reset;
    reg [7:0] opcode;

    wire [1:0] state;
    wire [3:0] alu_op;

    integer passed;
    integer failed;

    localparam FETCH   = 2'b00;
    localparam DECODE  = 2'b01;
    localparam EXECUTE = 2'b10;

    localparam OP_ADD = 4'b0000;

    control_unit uut (
        .clk(clk),
        .reset(reset),
        .opcode(opcode),
        .state(state),
        .alu_op(alu_op)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task check_state;
        input [1:0] expected_state;
        input [3:0] expected_alu_op;
        input check_alu;
        begin
            #1;

            if (state !== expected_state ||
                (check_alu && alu_op !== expected_alu_op)) begin

                $display("FAIL: state=%b alu_op=%b",
                         state, alu_op);

                $display("Expected: state=%b alu_op=%b",
                         expected_state, expected_alu_op);

                failed = failed + 1;
            end else begin
                $display("PASS: state=%b alu_op=%b",
                         state, alu_op);

                passed = passed + 1;
            end
        end
    endtask

    initial begin
        passed = 0;
        failed = 0;

        opcode = 8'h80;
        reset = 1;

        // TEST 1: Reset
        #2;
        check_state(FETCH, OP_ADD, 1);

        // Release reset
        @(negedge clk);
        reset = 0;

        // TEST 2: FETCH -> DECODE
        @(posedge clk);
        check_state(DECODE, OP_ADD, 1);

        // TEST 3: DECODE recognizes ADD A,B
        @(posedge clk);
        check_state(EXECUTE, OP_ADD, 1);

        // TEST 4: EXECUTE -> FETCH
        @(posedge clk);
        check_state(FETCH, OP_ADD, 1);

        // TEST 5: Unsupported opcode
        @(negedge clk);
        opcode = 8'hFF;

        @(posedge clk);
        check_state(DECODE, OP_ADD, 1);

        @(posedge clk);
        check_state(EXECUTE, OP_ADD, 1);

        // Summary
        $display("-----------------------------");
        $display("Control Unit Test Results");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("-----------------------------");

        if (failed != 0)
            $fatal(1, "Control unit tests failed");

        $finish;
    end

endmodule
