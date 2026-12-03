`timescale 1ns/1ps

module scheduler_tb;
    localparam int ROWS = 5;
    localparam int DATA_WIDTH = 16;
    localparam int ACC_WIDTH = 32;
    localparam int K_WIDTH = 16;
    localparam int ROW_W = $clog2(ROWS + 1);
    localparam int ROW_IDX_W = $clog2(ROWS);

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    logic busy, done;

    logic signed [DATA_WIDTH-1:0] A [0:ROWS-1][0:ROWS-1];
    logic signed [DATA_WIDTH-1:0] B [0:ROWS-1][0:ROWS-1];
    logic signed [ACC_WIDTH-1:0] C [0:ROWS-1][0:ROWS-1];
    integer expected [0:ROWS-1][0:ROWS-1];

    always #5 clk = ~clk;

    tpu_system #(
        .ROWS(ROWS),
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH),
        .K_WIDTH(K_WIDTH),
        .ROW_W(ROW_W),
        .ROW_IDX_W(ROW_IDX_W)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .A(A),
        .B(B),
        .C(C),
        .busy(busy),
        .done(done)
    );

    initial begin
        // A[i][k] = i + 1; B[k][j] = k + j + 1
        for (int i = 0; i < ROWS; i++) begin
            for (int j = 0; j < ROWS; j++) begin
                A[i][j] = i + 1;
                B[i][j] = i + j + 1;
                expected[i][j] = 0;
            end
        end

        for (int i = 0; i < ROWS; i++)
            for (int j = 0; j < ROWS; j++)
                for (int k = 0; k < ROWS; k++)
                    expected[i][j] += A[i][k] * B[k][j];

        repeat (3) @(negedge clk);
        rst_n = 1'b1;
        repeat (2) @(negedge clk);

        start = 1'b1;
        @(negedge clk);
        start = 1'b0;

        wait (done == 1'b1);
        #1;

        for (int i = 0; i < ROWS; i++) begin
            for (int j = 0; j < ROWS; j++) begin
                if ($signed(C[i][j]) !== expected[i][j]) begin
                    $error("Mismatch C[%0d][%0d]: got %0d, expected %0d",
                           i, j, $signed(C[i][j]), expected[i][j]);
                    $fatal(1);
                end
            end
        end

        $display("PASS");
        $finish;
    end

    initial begin
        repeat (200) @(posedge clk);
        $fatal(1, "TIMEOUT");
    end
endmodule

