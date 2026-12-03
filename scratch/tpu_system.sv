`include "tensor_core.sv"
`include "tensor_controller.sv"

module tpu_system #(
    parameter int ROWS = 5,
    parameter int DATA_WIDTH = 16,
    parameter int ACC_WIDTH = 32,
    parameter int K_WIDTH = 16,
    parameter int ROW_W = (ROWS <= 1) ? 1 : $clog2(ROWS + 1),
    parameter int ROW_IDX_W = (ROWS <= 1) ? 1 : $clog2(ROWS)
)(
    input  logic clk,
    input  logic rst_n,
    input  logic start,

    input  logic signed [DATA_WIDTH-1:0] A [0:ROWS-1][0:ROWS-1],
    input  logic signed [DATA_WIDTH-1:0] B [0:ROWS-1][0:ROWS-1],

    output logic signed [ACC_WIDTH-1:0] C [0:ROWS-1][0:ROWS-1],
    output logic busy,
    output logic done
);

    logic [1:0] tpu_start;
    logic [1:0] tpu_done;
    logic [1:0] controller_busy;
    logic [1:0] clear_acc;
    logic [1:0] array_enable;
    logic [K_WIDTH-1:0] k_count [0:1];

    logic [ROW_IDX_W-1:0] row_start [2];
    logic [ROW_W-1:0] row_count [2];

    logic signed [ACC_WIDTH-1:0] C0 [0:ROWS-1][0:ROWS-1];
    logic signed [ACC_WIDTH-1:0] C1 [0:ROWS-1][0:ROWS-1];

    scheduler #(
        .ROWS(ROWS),
        .ROW_W(ROW_W),
        .ROW_IDX_W(ROW_IDX_W)
    ) u_scheduler (
        .clk       (clk),
        .rst_n     (rst_n),
        .start     (start),
        .tpu_done  (tpu_done),
        .tpu_start (tpu_start),
        .row_start (row_start),
        .row_count (row_count),
        .busy      (busy),
        .done      (done)
    );

    tensor_controller #(.K_WIDTH(K_WIDTH)) u_controller0 (
        .clk(clk), .rst(rst_n), .start(tpu_start[0]), .K(K_WIDTH'(ROWS)),
        .clear_acc(clear_acc[0]), .array_enable(array_enable[0]),
        .busy(controller_busy[0]), .done(tpu_done[0]), .k_count(k_count[0])
    );

    tensor_controller #(.K_WIDTH(K_WIDTH)) u_controller1 (
        .clk(clk), .rst(rst_n), .start(tpu_start[1]), .K(K_WIDTH'(ROWS)),
        .clear_acc(clear_acc[1]), .array_enable(array_enable[1]),
        .busy(controller_busy[1]), .done(tpu_done[1]), .k_count(k_count[1])
    );

    tensor_core #(
        .SIZE(ROWS), .DATA_WIDTH(DATA_WIDTH), .ACC_WIDTH(ACC_WIDTH),
        .K_WIDTH(K_WIDTH), .ROW_IDX_W(ROW_IDX_W), .ROW_COUNT_W(ROW_W)
    ) u_core0 (
        .clk(clk), .rst_n(rst_n),
        .array_enable(array_enable[0]), .clear_acc(clear_acc[0]),
        .k_count(k_count[0]), .row_start(row_start[0]), .row_count(row_count[0]),
        .A(A), .B(B), .C(C0)
    );

    tensor_core #(
        .SIZE(ROWS), .DATA_WIDTH(DATA_WIDTH), .ACC_WIDTH(ACC_WIDTH),
        .K_WIDTH(K_WIDTH), .ROW_IDX_W(ROW_IDX_W), .ROW_COUNT_W(ROW_W)
    ) u_core1 (
        .clk(clk), .rst_n(rst_n),
        .array_enable(array_enable[1]), .clear_acc(clear_acc[1]),
        .k_count(k_count[1]), .row_start(row_start[1]), .row_count(row_count[1]),
        .A(A), .B(B), .C(C1)
    );

 
    always_comb begin
        for (int r = 0; r < ROWS; r++)
            for (int c = 0; c < ROWS; c++)
                C[r][c] = '0;

        for (int r = 0; r < ROWS; r++) begin
            if ((r < row_count[0]) && ((row_start[0] + r) < ROWS))
                for (int c = 0; c < ROWS; c++)
                    C[row_start[0] + r][c] = C0[r][c];

            if ((r < row_count[1]) && ((row_start[1] + r) < ROWS))
                for (int c = 0; c < ROWS; c++)
                    C[row_start[1] + r][c] = C1[r][c];
        end
    end

endmodule

