`include "tensor_op.sv"

module tensor_array #(
    parameter int SIZE = 4,
    parameter int DATA_WIDTH = 16,
    parameter int ACC_WIDTH = 32

    )( 
    input logic clk,
    input logic rst_n,

    input logic clear_acc,
    input logic en,
    input logic [SIZE-1:0] row_enable,

    input logic signed [DATA_WIDTH-1:0]  a_in [0:SIZE-1],
    input logic signed [DATA_WIDTH-1:0]  b_in [0:SIZE-1], 

    output logic signed [ACC_WIDTH-1:0] result [0:SIZE-1][0:SIZE-1]
    );

    genvar i, j;

     generate
        for (i = 0; i < SIZE; i++) begin : ROW
            for (j = 0; j < SIZE; j++) begin : COL

                tensor_op #(
                    .DATA_WIDTH(DATA_WIDTH),
                    .ACC_WIDTH(ACC_WIDTH)) u_op ( 
                    .clk(clk),
                    .rst_n (rst_n),
                    .clear (clear_acc),
                    .en(en && row_enable[i]),
                    .a(a_in[i]),
                    .b(b_in[j]),
                    .acc(result[i][j])
                );

            end
        end
    endgenerate

endmodule 
