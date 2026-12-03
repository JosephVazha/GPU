
module tensor_controller #(
    parameter int K_WIDTH = 16
)(
    input  logic clk,
    input  logic rst,

    input  logic start,
    input  logic [K_WIDTH-1:0] K,

    output logic clear_acc,
    output logic array_enable,
    output logic busy,
    output logic done,

    output logic [K_WIDTH-1:0] k_count
);

    typedef enum logic [1:0] {
        IDLE,
        CLEAR,
        COMPUTE,
        DONE
    } state_t;

    state_t state, next_state;

    // State register
    always_ff @(posedge clk or negedge rst) begin
        if (!rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // State transition logic
    always_comb begin
        next_state = state;

        case (state)

            IDLE:
                if (start)
                    next_state = CLEAR;

            CLEAR: begin
                if (K == 0)
                    next_state = DONE;
                else 
                    next_state = COMPUTE;
                end

            COMPUTE:
                if (k_count == K - 1)
                    next_state = DONE;

            DONE:
                next_state = IDLE;

            default:
                next_state = IDLE;

        endcase
    end


    always_ff @(posedge clk or negedge rst) begin
        if (!rst)
            k_count <= '0;
        else if (state == CLEAR)
            k_count <= '0;
        else if (state == COMPUTE)
            k_count <= k_count + 1'b1;
    end


    always_comb begin
        clear_acc   = (state == CLEAR);
        array_enable = (state == COMPUTE);
        busy        = (state == CLEAR || state == COMPUTE);
        done        = (state == DONE);
    end

endmodule

