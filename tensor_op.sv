module tensor_op #(
    parameter int DATA_WIDTH = 16,
    parameter int ACC_WIDTH  = 32
)(
    input  logic clk,
    input  logic rst_n,   // Active-low reset
    input  logic en,
    input  logic clear,

    input  logic signed [DATA_WIDTH-1:0] a,
    input  logic signed [DATA_WIDTH-1:0] b,

    output logic signed [ACC_WIDTH-1:0] acc
);

    logic signed [2*DATA_WIDTH-1:0] product;

    assign product = a * b;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            acc <= '0;
        else if (clear)
            acc <= '0;
        else if (en)
            acc <= acc + product;
    end

endmodule

