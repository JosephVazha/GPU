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

    // Simulation-only performance monitor; excludes host setup and readback.
    longint cyc, reads, writes, read_wait, padding, compute, scheduling, reduction, division, other_cycles;
    longint steps, macs, useful_macs, points_done, batches, dispatch_sum, dispatch_start;
    longint active [0:3], useful [0:3];
    always @(posedge clk) begin
        if (!rst_n || (start && !busy)) begin
            cyc=0; reads=0; writes=0; read_wait=0; padding=0; compute=0;
            scheduling=0; reduction=0; division=0; other_cycles=0;
            steps=0; macs=0; useful_macs=0; points_done=0; batches=0;
            dispatch_sum=0; dispatch_start=0;
            for (int g=0;g<4;g++) begin active[g]=0; useful[g]=0; end
        end else if (busy) begin
            cyc++;
            if (dut.mem_en) begin
                if (dut.mem_we) writes++; else reads++;
            end
            // Each read is synchronous: request edge to consumer edge is one cycle.
            case (dut.state)
                4'd1: ;
                4'd2: read_wait++;
                4'd3: if (!dut.mem_en) padding++;
                4'd4: if (dut.base+32'(dut.slot)<dut.n) read_wait++; else padding++;
                4'd13: ;
                4'd5, 4'd6: begin
                    if (dut.state == 4'd5) dispatch_start=cyc;
                    if (dut.array_enable) begin
                        compute++; steps++; macs+=32;
                        if (dut.k_count==0) begin batches++; dispatch_sum+=cyc-dispatch_start; end
                        for (int g=0;g<4;g++) begin
                            active[g]++;
                            if (dut.base+32'(4*g)+32'(dut.k_count)<dut.n) begin
                                useful[g]++; points_done++; useful_macs+=4;
                            end
                        end
                    end else scheduling++;
                end
                4'd7, 4'd8: reduction++;
                4'd9, 4'd10, 4'd11, 4'd12: division++;
                default: other_cycles++;
            endcase
        end
    end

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
        @(negedge clk); start=0;
        cycles=0;
        while (!done) begin
            if (!busy || host_ready) $fatal(1,"bad busy signal");
            host_en=1; host_we=1; host_addr=0; host_wdata=12345;
            @(negedge clk); cycles++;
            if (cycles>MAX_POINTS*8+500) $fatal(1,"timeout");
        end
        host_en=0; host_we=0;
        check_word(0,64'(n)); check_word(1,m); check_word(2,b); check_word(3,64'(status));
        check_word(4,sx); check_word(5,sy); check_word(6,sxx); check_word(7,sxy);
        for (int j=0;j<4;j++) for (int k=0;k<4;k++) check_word(8+4*j+k,totals[j][k]);
        if (cyc != cycles) $fatal(1,"cycle monitor mismatch");
        if (cyc != reads+writes+read_wait+padding+compute+scheduling+reduction+division+other_cycles)
            $fatal(1,"cycle breakdown mismatch");
        if (points_done != (status==2?0:n)) $fatal(1,"point counter mismatch");
        $display("METRICS n=%0d mode=%0d cycles=%0d reads=%0d writes=%0d read_wait=%0d padding=%0d compute=%0d scheduling=%0d reduction=%0d division=%0d other=%0d steps=%0d macs=%0d useful_macs=%0d points_done=%0d batches=%0d dispatch_sum=%0d active0=%0d active1=%0d active2=%0d active3=%0d useful0=%0d useful1=%0d useful2=%0d useful3=%0d status=%0d",n,mode,cyc,reads,writes,read_wait,padding,compute,scheduling,reduction,division,other_cycles,steps,macs,useful_macs,points_done,batches,dispatch_sum,active[0],active[1],active[2],active[3],useful[0],useful[1],useful[2],useful[3],status);
        $display("PASS N=%0d batches=%0d slope=%0.6f intercept=%0.6f status=%0d compute_cycles=%0d",n,status==2?0:(n+15)/16,real'(m)/65536.0,real'(b)/65536.0,status,cycles);
    endtask

    initial begin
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
        $finish;
    end
endmodule
