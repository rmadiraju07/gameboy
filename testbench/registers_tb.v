
`timescale 1ns/1ps

module registers_tb;

    reg clk;
    reg reset;
    reg write_enable;
    reg [3:0] write_select;
    reg [7:0] write_data;

    reg [3:0] read_select_a;
    reg [3:0] read_select_b;

    wire [7:0] read_data_a;
    wire [7:0] read_data_b;

    integer tests_passed;
    integer tests_failed;

    registers uut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .write_select(write_select),
        .write_data(write_data),
        .read_select_a(read_select_a),
        .read_select_b(read_select_b),
        .read_data_a(read_data_a),
        .read_data_b(read_data_b)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Check both read ports
    task check_reads;
        input [7:0] expected_a;
        input [7:0] expected_b;
        begin
            #1;

            if (read_data_a !== expected_a ||
                read_data_b !== expected_b) begin

                $display("FAIL: Read A=%h (expected %h), Read B=%h (expected %h)",
                         read_data_a, expected_a,
                         read_data_b, expected_b);

                tests_failed = tests_failed + 1;
            end
            else begin
                $display("PASS: Read A=%h, Read B=%h",
                         read_data_a, read_data_b);

                tests_passed = tests_passed + 1;
            end
        end
    endtask

    // Write one byte into a selected register
    task write_register;
        input [3:0] selected_register;
        input [7:0] data;
        begin
            @(negedge clk);
            write_enable = 1;
            write_select = selected_register;
            write_data = data;

            @(negedge clk);
            write_enable = 0;
        end
    endtask

    initial begin
        tests_passed = 0;
        tests_failed = 0;

        reset = 1;
        write_enable = 0;
        write_select = 0;
        write_data = 0;
        read_select_a = 0;
        read_select_b = 1;

        // TEST 1: Reset
        #2;
        reset = 0;
        check_reads(8'h00, 8'h00);

        // TEST 2: Write A = 42
        write_register(4'b0000, 8'h42);
        read_select_a = 4'b0000;
        check_reads(8'h42, 8'h00);

        // TEST 3: Write B = 55 and C = AA
        write_register(4'b0001, 8'h55);
        write_register(4'b0010, 8'hAA);

        // TEST 4: Read B and C simultaneously
        read_select_a = 4'b0001;
        read_select_b = 4'b0010;
        check_reads(8'h55, 8'hAA);

        // TEST 5: F register lower nibble must remain zero
        write_register(4'b0101, 8'hFF);
        read_select_a = 4'b0101;
        check_reads(8'hF0, 8'hAA);

        // TEST 6: Write PC low byte = 34
        write_register(4'b1000, 8'h34);
        read_select_a = 4'b1000;
        check_reads(8'h34, 8'hAA);

        // TEST 7: Write PC high byte = 12
        write_register(4'b1001, 8'h12);
        read_select_a = 4'b1001;
        check_reads(8'h12, 8'hAA);

        // TEST 8: Write SP low byte = 78
        write_register(4'b1010, 8'h78);
        read_select_a = 4'b1010;
        check_reads(8'h78, 8'hAA);

        // TEST 9: Write SP high byte = 56
        write_register(4'b1011, 8'h56);
        read_select_a = 4'b1011;
        check_reads(8'h56, 8'hAA);

        // TEST 10: Verify write disabled
        write_enable = 0;
        write_select = 4'b0000;
        write_data = 8'hFF;
        @(negedge clk);
        read_select_a = 4'b0000;
        check_reads(8'h42, 8'hAA);

        // Summary
        $display("--------------------------------");
        $display("Register File Test Results");
        $display("Passed: %0d", tests_passed);
        $display("Failed: %0d", tests_failed);
        $display("--------------------------------");

        if (tests_failed != 0)
            $fatal(1, "Register file tests failed");

        $finish;
    end

endmodule
