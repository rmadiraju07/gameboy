
module alu (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [3:0] op,
    input  wire carry_in,

    output reg  [7:0] result,
    output reg zero,
    output reg subtract,
    output reg half_carry,
    output reg carry
);

    // Operation codes
    localparam OP_ADD = 4'b0000;
    localparam OP_ADC = 4'b0001;
    localparam OP_SUB = 4'b0010;
    localparam OP_SBC = 4'b0011;
    localparam OP_AND = 4'b0100;
    localparam OP_XOR = 4'b0101;
    localparam OP_OR  = 4'b0110;
    localparam OP_CP  = 4'b0111;

    // Wider intermediate results preserve carry/borrow information.
    reg [8:0] arithmetic_temp;
    reg [4:0] half_temp;

    always @(*) begin

        // Default assignments prevent unintended latches.
        result = 8'h00;
        zero = 1'b0;
        subtract = 1'b0;
        half_carry = 1'b0;
        carry = 1'b0;

        arithmetic_temp = 9'h000;
        half_temp = 5'h00;

        case (op)

            // ADD: A + B
            OP_ADD: begin
                arithmetic_temp = {1'b0, a} + {1'b0, b};
                half_temp = {1'b0, a[3:0]} + {1'b0, b[3:0]};

                result = arithmetic_temp[7:0];
                carry = arithmetic_temp[8];
                half_carry = half_temp[4];
            end

            // ADC: A + B + carry_in
            OP_ADC: begin
                arithmetic_temp = {1'b0, a} + {1'b0, b} + carry_in;

                half_temp = {1'b0, a[3:0]} + {1'b0, b[3:0]} + carry_in;

                result = arithmetic_temp[7:0];
                carry = arithmetic_temp[8];
                half_carry = half_temp[4];
            end

            // SUB: A - B
            OP_SUB, OP_CP: begin
                arithmetic_temp = {1'b0, a} - {1'b0, b};
                half_temp = {1'b0, a[3:0]} - {1'b0, b[3:0]};

                result = arithmetic_temp[7:0];
                carry = (a < b);
                half_carry = (a[3:0] < b[3:0]);
                subtract = 1'b1;
            end

            // SBC: A - B - carry_in
            OP_SBC: begin
                arithmetic_temp = {1'b0, a} - {1'b0, b} - carry_in;

                result = arithmetic_temp[7:0];
                carry = ({1'b0, a} < ({1'b0, b} + carry_in));

                half_carry = ({1'b0, a[3:0]} < ({1'b0, b[3:0]} + carry_in));

                subtract = 1'b1;
            end

            // AND
            OP_AND: begin
                result = a & b;
                half_carry = 1'b1;
            end

            // XOR
            OP_XOR: begin
                result = a ^ b;
            end

            // OR
            OP_OR: begin
                result = a | b;
            end

            default: begin
                result = 8'h00;
            end

        endcase

        // Zero flag applies to the ALU result.
        zero = (result == 8'h00);

    end

endmodule