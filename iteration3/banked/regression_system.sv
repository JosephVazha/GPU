`include "tensor_core.sv"
`include "tensor_controller.sv"
`include "shared_memory.sv"
`include "regression_divider.sv"

module regression_system #(
    parameter int MAX_POINTS = 1024,
    parameter int NUM_CORES = 4,
    parameter int NUM_BANKS = NUM_CORES,
    parameter int DATA_BASE = (8 + 4*NUM_CORES > 32) ? 8 + 4*NUM_CORES : 32,
    parameter int ADDR_WIDTH = $clog2(MAX_POINTS + DATA_BASE)
)(
    input logic clk, rst_n, start,
    input logic host_en, host_we,
    input logic [ADDR_WIDTH-1:0] host_addr,
    input logic signed [63:0] host_wdata,
    output logic signed [63:0] host_rdata,
    output logic host_ready, host_rvalid,
    output logic busy, done
);
    localparam int BATCH_SIZE = 4*NUM_CORES;
    // One bank serves a fixed set of cores. Supported NUM_BANKS divides NUM_CORES.
    // Each core owns four adjacent samples in a batch, as in iteration 1.
    localparam int LOAD_STEPS = BATCH_SIZE / NUM_BANKS;
    localparam int BANK_WORDS = 4*((MAX_POINTS + 4*NUM_BANKS-1)/(4*NUM_BANKS));
    localparam int BANK_ADDR_WIDTH = $clog2(BANK_WORDS);
    localparam int BANK_SEL_WIDTH = (NUM_BANKS > 1) ? $clog2(NUM_BANKS) : 1;
    localparam int SLOT_WIDTH = $clog2(LOAD_STEPS);
    localparam int STORE_WIDTH = $clog2(8 + 4*NUM_CORES);
    typedef enum logic [3:0] {
        IDLE, COUNT_REQ, COUNT_DATA, LOAD_REQ, LOAD_DATA,
        CORE_START, CORE_WAIT, REDUCE, NUMERATORS, SLOPE_START,
        SLOPE_WAIT, INTERCEPT_START, INTERCEPT_WAIT, STORE, FINISH
    } state_t;
    state_t state;
    logic mem_en, mem_we;
    logic [ADDR_WIDTH-1:0] mem_addr;
    logic signed [63:0] mem_wdata, mem_rdata;
    logic host_input_valid, host_read_is_data;
    logic [31:0] host_point;
    logic [BANK_SEL_WIDTH-1:0] host_bank, host_read_bank;
    logic [BANK_ADDR_WIDTH-1:0] host_bank_addr, compute_bank_addr;
    wire [NUM_BANKS-1:0] bank_valid_mask;
    wire [NUM_BANKS-1:0] bank_read_mask; // accepted internal input reads
    wire [NUM_BANKS-1:0] bank_capture_mask;
    logic signed [63:0] bank_rdata [0:NUM_BANKS-1];
    logic [31:0] n, base;
    logic [SLOT_WIDTH-1:0] slot;
    logic [STORE_WIDTH-1:0] store_index;
    logic signed [15:0] x [0:NUM_CORES-1][0:3], y [0:NUM_CORES-1][0:3];
    wire signed [63:0] partial [0:NUM_CORES-1][0:3];
    logic signed [63:0] totals [0:NUM_CORES-1][0:3];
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
    // Separate count/result memory and banked input storage expose the original
    // host address map and retain all 64 bits of host-written input words.
    assign host_input_valid = (32'(host_addr) >= 32'(DATA_BASE)) &&
                              (32'(host_addr) < 32'(DATA_BASE + MAX_POINTS));
    assign host_point = 32'(host_addr) - 32'(DATA_BASE);
    assign host_bank = BANK_SEL_WIDTH'((host_point / 4) % NUM_BANKS);
    assign host_bank_addr = BANK_ADDR_WIDTH'((host_point / (4*NUM_BANKS))*4 + host_point % 4);
    // base is always a multiple of 4*NUM_CORES. As NUM_BANKS divides NUM_CORES,
    // all banks read the same local address on a given LOAD_REQ.
    assign compute_bank_addr = BANK_ADDR_WIDTH'(base / NUM_BANKS + 32'(slot));
    assign host_rdata = host_read_is_data ? bank_rdata[host_read_bank] : mem_rdata;
    shared_memory #(.WORDS(DATA_BASE), .ADDR_WIDTH(ADDR_WIDTH)) u_mem (
        .clk(clk), .en(mem_en), .we(mem_we), .addr(mem_addr),
        .wdata(mem_wdata), .rdata(mem_rdata)
    );


    // A separate synchronous RAM instance per bank allows NUM_BANKS reads
    // in one cycle. The host still accesses one logical address per request.
    for (genvar b = 0; b < NUM_BANKS; b++) begin : input_banks
        wire host_select = host_ready && host_en && host_input_valid &&
                           (host_bank == BANK_SEL_WIDTH'(b));
        wire [31:0] sample_index = base +
            32'(4*((int'(slot)/4)*NUM_BANKS + b) + (int'(slot)%4));
        assign bank_valid_mask[b] = sample_index < n;
        assign bank_read_mask[b] = (state == LOAD_REQ) && bank_valid_mask[b];
        assign bank_capture_mask[b] = (state == LOAD_DATA) && bank_valid_mask[b];
        wire bank_en = host_select || bank_read_mask[b];
        wire bank_we = host_select && host_we;
        wire [BANK_ADDR_WIDTH-1:0] bank_addr =
            host_select ? host_bank_addr : compute_bank_addr;
        shared_memory #(.WORDS(BANK_WORDS), .ADDR_WIDTH(BANK_ADDR_WIDTH)) u_input (
            .clk(clk), .en(bank_en), .we(bank_we), .addr(bank_addr),
            .wdata(host_wdata), .rdata(bank_rdata[b])
        );
    end

    tensor_controller u_controller (
        .clk(clk), .rst(rst_n), .start(state == CORE_START), .K(16'd4),
        .clear_acc(clear_acc), .array_enable(array_enable),
        .busy(core_busy), .done(core_done), .k_count(k_count)
    );

    for (genvar g = 0; g < NUM_CORES; g++) begin : cores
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

    // reduce partial sums with a balanced tree
    localparam int TREE_LEAVES = 1 << $clog2(NUM_CORES);
    wire signed [63:0] tree [1:2*TREE_LEAVES-1][0:3];
    for (genvar i=0; i<TREE_LEAVES; i++) begin : leaves
        for (genvar k=0; k<4; k++) begin : fields
            if (i < NUM_CORES) assign tree[TREE_LEAVES+i][k] = partial[i][k];
            else assign tree[TREE_LEAVES+i][k] = 64'sd0;
        end
    end
    for (genvar i=1; i<TREE_LEAVES; i++) begin : nodes
        for (genvar k=0; k<4; k++) begin : fields
            assign tree[i][k] = tree[2*i][k] + tree[2*i+1][k];
        end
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
        if (host_ready && host_en && !host_input_valid && 32'(host_addr) < 32'(DATA_BASE)) begin
            mem_en = 1; mem_we = host_we;
            mem_addr = host_addr; mem_wdata = host_wdata;
        end else if (state == COUNT_REQ) begin
            mem_en = 1;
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
                default: mem_wdata = totals[(int'(store_index)-8)/4][int'(store_index)%4];
            endcase
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE; done <= 0; host_rvalid <= 0;
            host_read_is_data <= 0; host_read_bank <= 0;
            n <= 0; base <= 0; slot <= 0; store_index <= 1;
            sx <= 0; sy <= 0; sxx <= 0; sxy <= 0;
            denominator <= 0; slope_num <= 0; intercept_num <= 0;
            slope <= 0; intercept <= 0; status <= 0;
            for (int g=0; g<NUM_CORES; g++)
                for (int k=0; k<4; k++) totals[g][k] <= 0;
        end else begin
            done <= 0;
            host_rvalid <= host_ready && host_en && !host_we;
            if (host_ready && host_en && !host_we) begin
                host_read_is_data <= host_input_valid;
                host_read_bank <= host_bank;
            end
            case (state)
                IDLE: if (start) begin
                    base <= 0; slot <= 0; status <= 0;
                    sx <= 0; sy <= 0; sxx <= 0; sxy <= 0;
                    slope <= 0; intercept <= 0;
                    for (int g=0; g<NUM_CORES; g++)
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
                    // Each group of NUM_BANKS cores captures one point per
                    // bank. Four steps populate each core's four samples.
                    // Out-of-range points are explicitly zero padded.
                    for (int g=0; g<NUM_CORES; g++) begin
                        if ((int'(slot)/4) == (g/NUM_BANKS)) begin
                            if (bank_capture_mask[g%NUM_BANKS]) begin
                                x[g][int'(slot)%4] <= bank_rdata[g%NUM_BANKS][15:0];
                                y[g][int'(slot)%4] <= bank_rdata[g%NUM_BANKS][31:16];
                            end else begin
                                x[g][int'(slot)%4] <= 0;
                                y[g][int'(slot)%4] <= 0;
                            end
                        end
                    end
                    if (slot == SLOT_WIDTH'(LOAD_STEPS-1)) state <= CORE_START;
                    else begin slot <= slot + 1'b1; state <= LOAD_REQ; end
                end
                CORE_START: state <= CORE_WAIT;
                CORE_WAIT: if (core_done) state <= REDUCE;
                REDUCE: begin
                    sx <= sx + tree[1][0];
                    sy <= sy + tree[1][1];
                    sxx <= sxx + tree[1][2];
                    sxy <= sxy + tree[1][3];
                    for (int g=0; g<NUM_CORES; g++)
                        for (int k=0; k<4; k++) totals[g][k] <= totals[g][k] + partial[g][k];
                    if (base + 32'(BATCH_SIZE) >= n) state <= NUMERATORS;
                    else begin base <= base + 32'(BATCH_SIZE); slot <= 0; state <= LOAD_REQ; end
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
                    if (store_index == STORE_WIDTH'(7+4*NUM_CORES)) state <= FINISH;
                    else store_index <= store_index + 1'b1;
                end
                FINISH: begin done <= 1; state <= IDLE; end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
