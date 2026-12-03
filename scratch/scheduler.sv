`include "tensor_core.sv"
module scheduler #(
    parameter int ROWS     = 5,
    parameter int ROW_W    = (ROWS <= 1) ? 1 : $clog2(ROWS + 1),
    parameter int ROW_IDX_W = (ROWS <= 1) ? 1 : $clog2(ROWS)
)(
    input  logic                  clk,
    input  logic                  rst_n,     // Active-low reset
    input  logic                  start,
    input  logic [1:0]            tpu_done,

    output logic [1:0]            tpu_start,
    output logic [ROW_IDX_W-1:0]  row_start [2],
    output logic [ROW_W-1:0]      row_count [2],
    output logic                  busy,
    output logic                  done
);
    localparam int SIZE = ROWS;
    localparam int DATA_WIDTH = 16;
    localparam int ACC_WIDTH = 32;
    localparam int K_WIDTH = 16;
    
    logic signed [DATA_WIDTH-1:0] A [0:SIZE-1][0:SIZE-1];
    logic signed [DATA_WIDTH-1:0] B [0:SIZE-1][0:SIZE-1];
    
    logic signed [ACC_WIDTH-1:0] C0 [0:SIZE-1][0:SIZE-1];
    logic signed [ACC_WIDTH-1:0] C1 [0:SIZE-1][0:SIZE-1];
    
    logic [K_WIDTH-1:0] k_count0, k_count1;
    logic [1:0] controller_busy;
    logic [1:0] clear_acc, array_enable;
    typedef enum logic [1:0] {IDLE, RUN, FINISH} state_t;
    state_t state;

    logic [1:0] completed;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= IDLE;
            tpu_start  <= '0;
            completed  <= '0;
            busy       <= 1'b0;
            done       <= 1'b0;

            row_start[0] <= '0;
            row_start[1] <= '0;
            row_count[0] <= '0;
            row_count[1] <= '0;
        end else begin
            
            tpu_start <= '0;
            done      <= 1'b0;

            case (state)
                IDLE: begin
                    busy      <= 1'b0;
                    completed <= '0;

                    if (start) begin
                        
                        row_count[0] <= ROWS / 2 + ROWS % 2;
                        row_count[1] <= ROWS / 2;

                        row_start[0] <= '0;
                        row_start[1] <= ROWS / 2 + ROWS % 2;

                        tpu_start <= 2'b11;
                        busy      <= 1'b1;
                        state     <= RUN;
                    end
                end

                RUN: begin
                    completed <= completed | tpu_done;

                    if (&(completed | tpu_done))
                        state <= FINISH;
                end

                FINISH: begin
                    busy  <= 1'b0;
                    done  <= 1'b1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    busy  <= 1'b0;
                end
            endcase
        end
    end

endmodule

