`timescale 1ns/1ps
`include "regression_system.sv"

module regression_tb;
    parameter int MAX_POINTS = 1024;
    localparam int ADDR_WIDTH = $clog2(MAX_POINTS+32);
    logic clk=0, rst_n=0, start=0;
    logic host_en=0, host_we=0;
    logic [ADDR_WIDTH-1:0] host_addr=0;
    logic signed [63:0] host_wdata=0, host_rdata;
    logic host_ready, host_rvalid, busy, done;
    integer requested;
    always #5 clk = ~clk;
    regression_system #(.MAX_POINTS(MAX_POINTS)) dut (.*);
    localparam int NUM_CORES = 4;
    integer case_num = 0;
    integer current_n = 0;
    integer case_cycle = 0;
    integer case_logging = 0;
    integer csv_file;
    
    wire [15:0] mac_en [0:NUM_CORES-1];

    genvar g, i, j;

    generate
        for (g = 0; g < NUM_CORES; g++) begin : CORE_MON
            for (i = 0; i < 4; i++) begin : ROW_MON
                for (j = 0; j < 4; j++) begin : COL_MON
                    assign mac_en[g][i*4+j] =
                        dut.cores[g].u_core.u_array.ROW[i].COL[j].u_op.en;
                end
            end
        end
    endgenerate

        
    task automatic write_word(input int addr, input logic signed [63:0] value);
        @(negedge clk);
        if (!host_ready) $fatal(1,"memory not ready");
        host_en=1; host_we=1; host_addr=ADDR_WIDTH'(addr); host_wdata=value;
        @(negedge clk); host_en=0; host_we=0;
    endtask
    task automatic read_word(input int addr, output logic signed [63:0] value);
        @(negedge clk);
        if (!host_ready) $fatal(1,"memory not ready");
        host_en=1; host_we=0; host_addr=ADDR_WIDTH'(addr);
        @(negedge clk);
        if (!host_rvalid) $fatal(1,"missing memory response");
        value=host_rdata; host_en=0;
    endtask
    task automatic check_word(input int addr, input logic signed [63:0] expected);
        logic signed [63:0] value;
        read_word(addr,value);
        if (value !== expected) $fatal(1,"address %0d got %0d expected %0d",addr,value,expected);
    endtask
    task automatic run_case(input int n, input int mode);
        logic signed [15:0] x,y;
        logic signed [63:0] sx,sy,sxx,sxy,d,m,b,rx,ry;
        logic signed [63:0] totals [0:3][0:3];
        int cycles,g,status;
        sx=0; sy=0; sxx=0; sxy=0; m=0; b=0; status=0;
        for (int j=0;j<4;j++) for (int k=0;k<4;k++) totals[j][k]=0;
        write_word(0,64'(n));
        if (n<2 || n>MAX_POINTS) status=2;
        else begin
            for (int i=0;i<n;i++) begin
                x=16'(i+1); y=16'(2*(i+1)+3);
                if (mode==1) begin x=16'(i-8); y=16'(-3*(i-8)+5); end
                if (mode==2) begin x=16'(i-8); y=16'((i-8)*(i-8)%101); end
                if (mode==3) begin x=7; y=16'(i); end
                if (mode==4) begin x=(i%2==0)?16'sh8000:16'sh7fff; y=x; end
                write_word(32+i,$signed({32'b0,y,x}));
                rx=64'(x); ry=64'(y);
                sx+=rx; sy+=ry; sxx+=rx*rx; sxy+=rx*ry;
                g=(i%16)/4;
                totals[g][0]+=rx; totals[g][1]+=ry;
                totals[g][2]+=rx*rx; totals[g][3]+=rx*ry;
            end
            d=64'(n)*sxx-sx*sx;
            if (d==0) status=1;
            else begin
                m=64'(((128'(n)*128'(sxy)-128'(sx)*128'(sy))<<<16)/128'(d));
                b=64'(((128'(sy)*128'(sxx)-128'(sx)*128'(sxy))<<<16)/128'(d));
            end
        end
        @(negedge clk); start=1;
        case_num++; current_n = n; case_cycle = 0; case_logging = 1;
        @(negedge clk); start=0;
        cycles=0;
        while (!done) begin
            if (!busy || host_ready) $fatal(1,"bad busy signal");
            host_en=1; host_we=1; host_addr=0; host_wdata=12345;
            @(negedge clk); cycles++;
            if (cycles>MAX_POINTS*8+500) $fatal(1,"timeout");
        end
        case_logging = 0;
        host_en=0; host_we=0;
        check_word(0,64'(n)); check_word(1,m); check_word(2,b); check_word(3,64'(status));
        check_word(4,sx); check_word(5,sy); check_word(6,sxx); check_word(7,sxy);
        for (int j=0;j<4;j++) for (int k=0;k<4;k++) check_word(8+4*j+k,totals[j][k]);
        $display("PASS N=%0d batches=%0d slope=%0.6f intercept=%0.6f status=%0d compute_cycles=%0d",n,status==2?0:(n+15)/16,real'(m)/65536.0,real'(b)/65536.0,status,cycles);
        
    endtask
    initial begin 
        csv_file = $fopen("results/core_utilization.csv", "w");
        $fdisplay(csv_file, "Case,N,Cycle,Core0,Core1,Core2,Core3");
        repeat (3) @(negedge clk); rst_n=1;
        if ($value$plusargs("POINTS=%d",requested)) begin
            if (requested<2 || requested>MAX_POINTS || requested>16382)
                $fatal(1,"POINTS must be between 2 and %0d (generator limit 16382)",MAX_POINTS);
            run_case(requested,0);
        end else begin
            run_case(2,0);
            if (MAX_POINTS>=15) run_case(15,0);
            if (MAX_POINTS>=16) run_case(16,0);
            if (MAX_POINTS>=17) run_case(17,0);
            if (MAX_POINTS>=100) run_case(100,0);
            if (MAX_POINTS>=256) run_case(256,0);
            if (MAX_POINTS>=1024) run_case(1024,0);
            if (MAX_POINTS>=17) begin run_case(17,1); run_case(17,2); run_case(17,3); run_case(17,4); end
            run_case(0,0); run_case(1,0); run_case(MAX_POINTS+1,0);
            $display("ALL REGRESSION TESTS PASSED");
        end
        $fclose(csv_file);
        $finish;
    end
    always @(posedge clk) begin
        if (rst_n && case_logging) 
            begin 
            $fdisplay(csv_file, "%0d, %0d, %0d,%0d,%0d,%0d,%0d",
                case_num,
                current_n,
                case_cycle,
                $countones(mac_en[0]),
                $countones(mac_en[1]),
                $countones(mac_en[2]),
                $countones(mac_en[3]) 
            );
            case_cycle++;
             
        end
    end
endmodule
