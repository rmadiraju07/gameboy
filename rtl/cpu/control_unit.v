
module control_unit (
    input clk,
    input reset,
    input [7:0] opcode,
    output reg [1:0] state,
    output reg [3:0] alu_op
);

localparam FETCH   = 2'b00;
localparam DECODE  = 2'b01;
localparam EXECUTE = 2'b10;
localparam OP_ADD = 4'b0000;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        state <= FETCH;
        alu_op <= 4'b0000;
    end else begin
        case (state)

            FETCH: begin
                state <= DECODE;
            end

            DECODE: begin
                case (opcode)
                    8'h80: begin
                        alu_op <= OP_ADD;
                    end

                    default: begin
                        alu_op <= 4'b0000;
                    end
                endcase

                state <= EXECUTE;
            end

            EXECUTE: begin
                state <= FETCH;
            end

            default: begin
                state <= FETCH;
            end

        endcase
    end
end
endmodule