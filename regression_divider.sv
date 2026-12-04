module regression_divider (
    input logic clk, rst_n, start,
    input logic signed [95:0] numerator,
    input logic [63:0] denominator,
    output logic done,
    output logic signed [63:0] result
);
    logic running, negative;
    logic [6:0] count;
    logic [95:0] dividend, quotient, next_quotient;
    logic [63:0] divisor, remainder;
    logic [64:0] trial, next_remainder;

    always_comb begin
        trial = {remainder, dividend[95]};
        next_quotient = quotient << 1;
        next_remainder = trial;
        if (trial >= {1'b0, divisor}) begin
            next_remainder = trial - {1'b0, divisor};
            next_quotient[0] = 1'b1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            running <= 0;
            done <= 0;
            negative <= 0;
            count <= 0;
            dividend <= 0;
            quotient <= 0;
            divisor <= 0;
            remainder <= 0;
            result <= 0;
        end else begin
            done <= 0;
            if (start && !running) begin
                if (denominator == 0) begin
                    result <= 0;
                    done <= 1;
                end else begin
                    negative <= numerator[95];
                    dividend <= numerator[95] ? $unsigned(-numerator) : $unsigned(numerator);
                    divisor <= denominator;
                    quotient <= 0;
                    remainder <= 0;
                    count <= 0;
                    running <= 1;
                end
            end else if (running) begin
                dividend <= dividend << 1;
                remainder <= next_remainder[63:0];
                quotient <= next_quotient;
                if (count == 95) begin
                    result <= negative ? -$signed(next_quotient[63:0]) : $signed(next_quotient[63:0]);
                    running <= 0;
                    done <= 1;
                end else
                    count <= count + 1'b1;
            end
        end
    end
endmodule
