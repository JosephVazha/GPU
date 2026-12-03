
module mma #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH  = 32
)(
    input  logic clk,
    input  logic rst,

    input  logic start,
    output logic done,

    // Matrix A
    input logic signed [DATA_WIDTH-1:0] a00, a01,
    input logic signed [DATA_WIDTH-1:0] a10, a11,

    // Matrix B
    input logic signed [DATA_WIDTH-1:0] b00, b01,
    input logic signed [DATA_WIDTH-1:0] b10, b11,

    // Accumulator matrix C
    input logic signed [ACC_WIDTH-1:0] c00, c01,
    input logic signed [ACC_WIDTH-1:0] c10, c11,

    // Output matrix D
    output logic signed [ACC_WIDTH-1:0] d00, d01,
    output logic signed [ACC_WIDTH-1:0] d10, d11
);

    logic signed [ACC_WIDTH-1:0] result00;
    logic signed [ACC_WIDTH-1:0] result01;
    logic signed [ACC_WIDTH-1:0] result10;
    logic signed [ACC_WIDTH-1:0] result11;

    always_comb begin
        result00 = a00 * b00 + a01 * b10 + c00;
        result01 = a00 * b01 + a01 * b11 + c01;

        result10 = a10 * b00 + a11 * b10 + c10;
        result11 = a10 * b01 + a11 * b11 + c11;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            done <= 1'b0;
            d00  <= '0;
            d01  <= '0;
            d10  <= '0;
            d11  <= '0;
        end else begin
            done <= 1'b0;

            if (start) begin
                d00  <= result00;
                d01  <= result01;
                d10  <= result10;
                d11  <= result11;
                done <= 1'b1;
            end
        end
    end

endmodule

