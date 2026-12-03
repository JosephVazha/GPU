module scheduler_tb;

    localparam int ROWS       = 5;
    localparam int ROW_W      = $clog2(ROWS + 1);
    localparam int ROW_IDX_W  = $clog2(ROWS);

    logic clk = 0;
    logic rst_n = 0;
    logic start = 0;
    logic [1:0] tpu_done = '0;

    logic [1:0] tpu_start;
    logic [ROW_IDX_W-1:0] row_start [2];
    logic [ROW_W-1:0] row_count [2];
    logic busy, done;

    int cycles_left [2];

    scheduler #(
        .ROWS(ROWS),
        .ROW_W(ROW_W),
        .ROW_IDX_W(ROW_IDX_W)
    ) dut (
        .clk,
        .rst_n,
        .start,
        .tpu_done,
        .tpu_start,
        .row_start,
        .row_count,
        .busy,
        .done
    );

    always #5 clk = ~clk;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tpu_done <= '0;
            cycles_left[0] <= 0;
            cycles_left[1] <= 0;
        end else begin
            tpu_done <= '0;

            for (int i = 0; i < 2; i++) begin
                if (tpu_start[i])
                    cycles_left[i] <= 3 + i;
                else if (cycles_left[i] > 1)
                    cycles_left[i] <= cycles_left[i] - 1;
                else if (cycles_left[i] == 1) begin
                    cycles_left[i] <= 0;
                    tpu_done[i] <= 1'b1;
                end
            end
        end
    end

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait (tpu_start == 2'b11);
        #1;
        $display("TPU 0: rows %0d through %0d",
                 row_start[0], row_start[0] + row_count[0] - 1);
        $display("TPU 1: rows %0d through %0d",
                 row_start[1], row_start[1] + row_count[1] - 1);

        if (row_start[0] != 0 || row_count[0] != 3 ||
            row_start[1] != 3 || row_count[1] != 2)
            $fatal(1, "Error");

        wait (done);
        $display("PASS");
        $finish;
    end

    initial begin
        #200;
        $fatal(1, "Timeout");
    end

endmodule

