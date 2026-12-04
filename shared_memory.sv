module shared_memory #(
    parameter int WORDS = 1056,
    parameter int ADDR_WIDTH = $clog2(WORDS)
)(
    input logic clk, en, we,
    input logic [ADDR_WIDTH-1:0] addr,
    input logic signed [63:0] wdata,
    output logic signed [63:0] rdata
);
    logic signed [63:0] mem [0:WORDS-1];
    always_ff @(posedge clk) begin
        if (en && int'(addr) < WORDS) begin
            if (we) mem[addr] <= wdata;
            else rdata <= mem[addr];
        end
    end
endmodule
