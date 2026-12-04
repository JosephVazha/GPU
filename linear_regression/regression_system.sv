`include "tensor_core.sv"
`include "tensor_controller.sv"
`include "shared_memory.sv"
`include "regression_divider.sv"

module regression_system #(
    parameter int MAX_POINTS = 1024,
    parameter int ADDR_WIDTH = $clog2(MAX_POINTS + 32)
)(
    input logic clk, rst_n, start,
    input logic host_en, host_we,
    input logic [ADDR_WIDTH-1:0] host_addr,
    input logic signed [63:0] host_wdata,
    output logic signed [63:0] host_rdata,
    output logic host_ready, host_rvalid,
    output logic busy, done
);
    typedef enum logic [3:0] {
        IDLE, COUNT_REQ, COUNT_DATA, LOAD_REQ, LOAD_DATA,
        CORE_START, CORE_WAIT, REDUCE, NUMERATORS, SLOPE_START,
        SLOPE_WAIT, INTERCEPT_START, INTERCEPT_WAIT, STORE, FINISH
    } state_t;
    state_t state;
    logic mem_en, mem_we;
    logic [ADDR_WIDTH-1:0] mem_addr;
    logic signed [63:0] mem_wdata, mem_rdata;
    logic [31:0] n, base;
    logic [3:0] slot;
    logic [4:0] store_index;
    logic signed [15:0] x [0:3][0:3], y [0:3][0:3];
    wire signed [63:0] partial [0:3][0:3];
    logic signed [63:0] totals [0:3][0:3];
    logic signed [63:0] sx, sy, sxx, sxy;
    logic signed [63:0] denominator, slope, intercept;
    logic signed [79:0] slope_num, intercept_num;
    logic [1:0] status;
    logic clear_acc, array_enable, core_done, core_busy;
    logic [15:0] k_count;
    logic div_start, div_done;
    logic signed [95:0] div_numerator;
    logic signed [63:0] div_result;

    assign busy = state != IDLE;
    assign host_ready = rst_n && state == IDLE && !start;
    assign host_rdata = mem_rdata;
    shared_memory #(.WORDS(MAX_POINTS+32), .ADDR_WIDTH(ADDR_WIDTH)) u_mem (
        .clk(clk), .en(mem_en), .we(mem_we), .addr(mem_addr),
        .wdata(mem_wdata), .rdata(mem_rdata)
    );

    tensor_controller u_controller (
        .clk(clk), .rst(rst_n), .start(state == CORE_START), .K(16'd4),
        .clear_acc(clear_acc), .array_enable(array_enable),
        .busy(core_busy), .done(core_done), .k_count(k_count)
    );

    for (genvar g = 0; g < 4; g++) begin : cores
        wire signed [15:0] A [0:3][0:3];
        wire signed [15:0] B [0:3][0:3];
        wire signed [39:0] C [0:3][0:3];

        for (genvar k = 0; k < 4; k++) begin : samples
            assign A[0][k] = 16'sd1;
            assign A[1][k] = x[g][k];
            assign A[2][k] = 16'sd0;
            assign A[3][k] = 16'sd0;
            assign B[k][0] = 16'sd1;
            assign B[k][1] = x[g][k];
            assign B[k][2] = y[g][k];
            assign B[k][3] = 16'sd0;
        end

        tensor_core #(.SIZE(4), .DATA_WIDTH(16), .ACC_WIDTH(40)) u_core (
            .clk(clk), .rst_n(rst_n), .array_enable(array_enable),
            .clear_acc(clear_acc), .k_count(k_count),
            .row_start(2'd0), .row_count(3'd2), .A(A), .B(B), .C(C)
        );

        assign partial[g][0] = {{24{C[0][1][39]}}, C[0][1]};
        assign partial[g][1] = {{24{C[0][2][39]}}, C[0][2]};
        assign partial[g][2] = {{24{C[1][1][39]}}, C[1][1]};
        assign partial[g][3] = {{24{C[1][2][39]}}, C[1][2]};
    end

    assign div_start = (state == SLOPE_START && denominator != 0) || state == INTERCEPT_START;
    assign div_numerator = (state == INTERCEPT_START || state == INTERCEPT_WAIT)
        ? $signed({intercept_num, 16'b0}) : $signed({slope_num, 16'b0});
    regression_divider u_divider (
        .clk(clk), .rst_n(rst_n), .start(div_start),
        .numerator(div_numerator), .denominator($unsigned(denominator)),
        .done(div_done), .result(div_result)
    );

    always_comb begin
        mem_en = 0; mem_we = 0; mem_addr = 0; mem_wdata = 0;
        if (host_ready && host_en) begin
            mem_en = 1; mem_we = host_we;
            mem_addr = host_addr; mem_wdata = host_wdata;
        end else if (state == COUNT_REQ) begin
            mem_en = 1;
        end else if (state == LOAD_REQ && base + 32'(slot) < n) begin
            mem_en = 1;
            mem_addr = ADDR_WIDTH'(32 + base + 32'(slot));
        end else if (state == STORE) begin
            mem_en = 1; mem_we = 1; mem_addr = ADDR_WIDTH'(store_index);
            case (store_index)
                1: mem_wdata = slope;
                2: mem_wdata = intercept;
                3: mem_wdata = {62'b0,status};
                4: mem_wdata = sx;
                5: mem_wdata = sy;
                6: mem_wdata = sxx;
                7: mem_wdata = sxy;
                default: mem_wdata = totals[(store_index-8)>>2][store_index[1:0]];
            endcase
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE; done <= 0; host_rvalid <= 0;
            n <= 0; base <= 0; slot <= 0; store_index <= 1;
            sx <= 0; sy <= 0; sxx <= 0; sxy <= 0;
            denominator <= 0; slope_num <= 0; intercept_num <= 0;
            slope <= 0; intercept <= 0; status <= 0;
            for (int g=0; g<4; g++)
                for (int k=0; k<4; k++) totals[g][k] <= 0;
        end else begin
            done <= 0;
            host_rvalid <= host_ready && host_en && !host_we;
            case (state)
                IDLE: if (start) begin
                    base <= 0; slot <= 0; status <= 0;
                    sx <= 0; sy <= 0; sxx <= 0; sxy <= 0;
                    slope <= 0; intercept <= 0;
                    for (int g=0; g<4; g++)
                        for (int k=0; k<4; k++) totals[g][k] <= 0;
                    state <= COUNT_REQ;
                end
                COUNT_REQ: state <= COUNT_DATA;
                COUNT_DATA: begin
                    if (mem_rdata < 2 || mem_rdata > 64'(MAX_POINTS)) begin
                        status <= 2; store_index <= 1; state <= STORE;
                    end else begin
                        n <= mem_rdata[31:0]; state <= LOAD_REQ;
                    end
                end
                LOAD_REQ: state <= LOAD_DATA;
                LOAD_DATA: begin
                    if (base + 32'(slot) < n) begin
                        x[slot[3:2]][slot[1:0]] <= mem_rdata[15:0];
                        y[slot[3:2]][slot[1:0]] <= mem_rdata[31:16];
                    end else begin
                        x[slot[3:2]][slot[1:0]] <= 0;
                        y[slot[3:2]][slot[1:0]] <= 0;
                    end
                    if (slot == 15) state <= CORE_START;
                    else begin slot <= slot + 1'b1; state <= LOAD_REQ; end
                end
                CORE_START: state <= CORE_WAIT;
                CORE_WAIT: if (core_done) state <= REDUCE;
                REDUCE: begin
                    sx <= sx + partial[0][0] + partial[1][0] + partial[2][0] + partial[3][0];
                    sy <= sy + partial[0][1] + partial[1][1] + partial[2][1] + partial[3][1];
                    sxx <= sxx + partial[0][2] + partial[1][2] + partial[2][2] + partial[3][2];
                    sxy <= sxy + partial[0][3] + partial[1][3] + partial[2][3] + partial[3][3];
                    for (int g=0; g<4; g++)
                        for (int k=0; k<4; k++) totals[g][k] <= totals[g][k] + partial[g][k];
                    if (base + 32'd16 >= n) state <= NUMERATORS;
                    else begin base <= base + 32'd16; slot <= 0; state <= LOAD_REQ; end
                end
                NUMERATORS: begin
                    denominator <= $signed({32'b0,n}) * sxx - sx*sx;
                    slope_num <= $signed({48'b0,n}) * 80'(sxy) - 80'(sx)*80'(sy);
                    intercept_num <= 80'(sy)*80'(sxx) - 80'(sx)*80'(sxy);
                    state <= SLOPE_START;
                end
                SLOPE_START: begin
                    if (denominator == 0) begin
                        status <= 1; store_index <= 1; state <= STORE;
                    end else state <= SLOPE_WAIT;
                end
                SLOPE_WAIT: if (div_done) begin slope <= div_result; state <= INTERCEPT_START; end
                INTERCEPT_START: state <= INTERCEPT_WAIT;
                INTERCEPT_WAIT: if (div_done) begin
                    intercept <= div_result; store_index <= 1; state <= STORE;
                end
                STORE: begin
                    if (store_index == 23) state <= FINISH;
                    else store_index <= store_index + 1'b1;
                end
                FINISH: begin done <= 1; state <= IDLE; end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
