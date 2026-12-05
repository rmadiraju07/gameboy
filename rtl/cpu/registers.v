module registers (
    input clk,
    input reset,
    input write_enable,
    input [3:0] write_select,
    input [7:0] write_data,
    input [3:0] read_select_a,
    input [3:0] read_select_b,
    output reg [7:0] read_data_a,
    output reg [7:0] read_data_b
);

reg [7:0] a, b, c, d, e, f, h, l;
reg [15:0] pc, sp;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        a <= 8'h00;
        b <= 8'h00;
        c <= 8'h00;
        d <= 8'h00;
        e <= 8'h00;
        f <= 8'h00;
        h <= 8'h00;
        l <= 8'h00;
        pc <= 16'h0000;
        sp <= 16'h0000;
    end else if (write_enable) begin
        case (write_select)
            4'b0000: a <= write_data;
            4'b0001: b <= write_data;
            4'b0010: c <= write_data;
            4'b0011: d <= write_data;
            4'b0100: e <= write_data;
            4'b0101: f <= {write_data[7:4], 4'b0000};
            4'b0110: h <= write_data;
            4'b0111: l <= write_data;
            4'b1000: pc[7:0] <= write_data;
            4'b1001: pc[15:8] <= write_data;
            4'b1010: sp[7:0] <= write_data;
            4'b1011: sp[15:8] <= write_data;
            default: ; // Do nothing for invalid select
        endcase
    end
end

always @(*) begin
    case (read_select_a)
        4'b0000: read_data_a = a;
        4'b0001: read_data_a = b;
        4'b0010: read_data_a = c;
        4'b0011: read_data_a = d;
        4'b0100: read_data_a = e;
        4'b0101: read_data_a = f;
        4'b0110: read_data_a = h;
        4'b0111: read_data_a = l;
        4'b1000: read_data_a = pc[7:0];
        4'b1001: read_data_a = pc[15:8];
        4'b1010: read_data_a = sp[7:0];
        4'b1011: read_data_a = sp[15:8];
        default: read_data_a = 8'h00; // Default value for invalid select
    endcase

    case (read_select_b)
        4'b0000: read_data_b = a;
        4'b0001: read_data_b = b;
        4'b0010: read_data_b = c;
        4'b0011: read_data_b = d;
        4'b0100: read_data_b = e;
        4'b0101: read_data_b = f;
        4'b0110: read_data_b = h;
        4'b0111: read_data_b = l;
        4'b1000: read_data_b = pc[7:0];
        4'b1001: read_data_b = pc[15:8];
        4'b1010: read_data_b = sp[7:0];
        4'b1011: read_data_b = sp[15:8];
        default: read_data_b = 8'h00; // Default value for invalid select
    endcase
end

endmodule