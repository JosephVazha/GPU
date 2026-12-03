
`include "tensor_array.sv"

module tensor_core #(
    parameter int SIZE          = 4,
    parameter int DATA_WIDTH    = 16,
    parameter int ACC_WIDTH     = 32,
    parameter int K_WIDTH       = 16,
    parameter int ROW_IDX_W     = (SIZE <= 1) ? 1 : $clog2(SIZE),
    parameter int ROW_COUNT_W   = $clog2(SIZE + 1)
)(
    input  logic clk,
    input  logic rst_n,
    input  logic array_enable,
    input  logic clear_acc,

    input  logic [K_WIDTH-1:0] k_count,
    input  logic [ROW_IDX_W-1:0] row_start,
    input  logic [ROW_COUNT_W-1:0] row_count,

    input  logic signed [DATA_WIDTH-1:0] A [0:SIZE-1][0:SIZE-1],
    input  logic signed [DATA_WIDTH-1:0] B [0:SIZE-1][0:SIZE-1],

    //local
    output logic signed [ACC_WIDTH-1:0] C [0:SIZE-1][0:SIZE-1]
);

    logic signed [DATA_WIDTH-1:0] a_vec [0:SIZE-1];
    logic signed [DATA_WIDTH-1:0] b_vec [0:SIZE-1];
    logic [SIZE-1:0] row_enable;

    always_comb begin
        for (int i = 0; i < SIZE; i++) begin
            row_enable[i] = 1'b0;
            a_vec[i] = '0;

            if ((i < row_count) &&
                ((row_start + i) < SIZE) &&
                (k_count < SIZE)) begin
                row_enable[i] = 1'b1;
                a_vec[i] = A[row_start + i][k_count];
            end
        end

        for (int j = 0; j < SIZE; j++) begin
            b_vec[j] = '0;
            if (k_count < SIZE)
                b_vec[j] = B[k_count][j];
        end
    end

    tensor_array #(
        .SIZE(SIZE),
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) u_array (
        .clk        (clk),
        .rst_n      (rst_n),
        .clear_acc  (clear_acc),
        .en         (array_enable),
        .row_enable (row_enable),
        .a_in       (a_vec),
        .b_in       (b_vec),
        .result     (C)
    );

endmodule

