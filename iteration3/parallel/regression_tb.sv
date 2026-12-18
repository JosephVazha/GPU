`timescale 1ns/1ps
`include "regression_system.sv"

module regression_tb;
    parameter int MAX_POINTS = 1024;
    parameter int NUM_CORES = 4;
    parameter int NUM_BANKS = NUM_CORES;
    localparam int BATCH_SIZE = 4*NUM_CORES;
    localparam int DATA_BASE = (8 + 4*NUM_CORES > 32) ? 8 + 4*NUM_CORES : 32;
    localparam int ADDR_WIDTH = $clog2(MAX_POINTS+DATA_BASE);
    logic clk=0, rst_n=0, start=0;
    logic host_en=0, host_we=0;
    logic [ADDR_WIDTH-1:0] host_addr=0;
    logic signed [63:0] host_wdata=0, host_rdata;
    logic host_ready, host_rvalid, busy, done;
    integer requested;
    always #5 clk = ~clk;
    regression_system #(.MAX_POINTS(MAX_POINTS), .NUM_CORES(NUM_CORES), .NUM_BANKS(NUM_BANKS)) dut (.*);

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
        logic signed [63:0] totals [0:NUM_CORES-1][0:3];
        int cycles,g,status;
        // sample the state at the falling edge, before its next rising-edge action
        int count_cycles, load_cycles, pad_cycles, compute, schedule_cycles;
        int reduce_cycles, numerator_cycles, division_cycles, store_cycles, finish_cycles;
        int reads, writes, useful_slots, batch_count, latency_checks;
        logic [NUM_BANKS-1:0] pending_reads;
        int active_count;
        sx=0; sy=0; sxx=0; sxy=0; m=0; b=0; status=0;
        for (int j=0;j<NUM_CORES;j++) for (int k=0;k<4;k++) totals[j][k]=0;
        write_word(0,64'(n));
        if (n<2 || n>MAX_POINTS) status=2;
        else begin
            for (int i=0;i<n;i++) begin
                x=16'(i+1); y=16'(2*(i+1)+3);
                if (mode==1) begin x=16'(i-8); y=16'(-3*(i-8)+5); end
                if (mode==2) begin x=16'(i-8); y=16'((i-8)*(i-8)%101); end
                if (mode==3) begin x=7; y=16'(i); end
                if (mode==4) begin x=(i%2==0)?16'sh8000:16'sh7fff; y=x; end
                // Nonzero upper bits also test preservation of the host's 64-bit word.
                write_word(DATA_BASE+i,$signed({32'hA5A55A5A,y,x}));
                check_word(DATA_BASE+i,$signed({32'hA5A55A5A,y,x}));
                rx=64'(x); ry=64'(y);
                sx+=rx; sy+=ry; sxx+=rx*rx; sxy+=rx*ry;
                g=(i%BATCH_SIZE)/4;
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
        count_cycles=0; load_cycles=0; pad_cycles=0; compute=0; schedule_cycles=0;
        reduce_cycles=0; numerator_cycles=0; division_cycles=0; store_cycles=0; finish_cycles=0;
        reads=0; writes=0; useful_slots=0; batch_count=0; latency_checks=0; pending_reads=0;
        while (!done) begin
            // Numeric encodings match the regression_system.state_t enum.
            // COUNT_REQ=1, COUNT_DATA=2, LOAD_REQ=3, LOAD_DATA=4, CORE_START=5,
            // CORE_WAIT=6, REDUCE=7, NUMERATORS=8, division=9..10, STORE=13, FINISH=14.
            case (dut.state)
                4'd1,4'd2: count_cycles++;
                4'd3,4'd4: begin
                    if (dut.mem_en) $fatal(1,"input loading accessed count/result memory");
                    if (dut.state == 4'd3) begin
                        if (pending_reads != 0) $fatal(1,"overlapping input requests");
                        pending_reads=dut.bank_read_mask;
                        active_count=$countones(pending_reads);
                        reads+=active_count;
                    end else begin
                        if (pending_reads !== dut.bank_capture_mask)
                            $fatal(1,"bank read/capture mask mismatch");
                        active_count=$countones(dut.bank_capture_mask);
                        latency_checks+=active_count;
                        pending_reads=0;
                    end
                    if (active_count>0) load_cycles++;
                    else pad_cycles++;
                end
                4'd5,4'd6: begin
                    if (dut.array_enable) begin
                        compute++;
                        for (int c=0; c<NUM_CORES; c++)
                            if (dut.base + 32'(4*c) + 32'(dut.k_count) < dut.n) useful_slots++;
                    end else schedule_cycles++;
                end
                4'd7: begin reduce_cycles++; batch_count++; end
                4'd8: numerator_cycles++;
                4'd9,4'd10: begin
                    division_cycles++;
                    if (dut.slope_done !== dut.intercept_done)
                        $fatal(1,"parallel dividers completed in different cycles");
                end
                4'd13: begin
                    store_cycles++;
                    if (!dut.mem_en || !dut.mem_we) $fatal(1,"missing store");
                    writes++;
                end
                4'd14: finish_cycles++;
                default: $fatal(1,"unexpected state while measuring: %0d",dut.state);
            endcase
            if (!busy || host_ready) $fatal(1,"bad busy signal");
            host_en=1; host_we=1; host_addr=0; host_wdata=12345;
            @(negedge clk); cycles++;
            if (cycles>MAX_POINTS*8+8*BATCH_SIZE+500) $fatal(1,"timeout");
        end
        if (cycles != count_cycles+load_cycles+pad_cycles+compute+schedule_cycles+reduce_cycles+numerator_cycles+division_cycles+store_cycles+finish_cycles)
            $fatal(1,"profile cycle accounting mismatch");
        if (division_cycles != ((status == 0) ? 98 : (status == 1 ? 1 : 0)))
            $fatal(1,"unexpected division cycles: %0d, status %0d",division_cycles,status);
        if (pending_reads != 0 || reads != latency_checks || writes != store_cycles)
            $fatal(1,"profile memory accounting mismatch");
        if (status != 2 && (reads != n || useful_slots != n || batch_count != (n+BATCH_SIZE-1)/BATCH_SIZE))
            $fatal(1,"profile work accounting mismatch");
        host_en=0; host_we=0;
        check_word(0,64'(n)); check_word(1,m); check_word(2,b); check_word(3,64'(status));
        check_word(4,sx); check_word(5,sy); check_word(6,sxx); check_word(7,sxy);
        for (int j=0;j<NUM_CORES;j++) for (int k=0;k<4;k++) check_word(8+4*j+k,totals[j][k]);
        $display("PASS N=%0d batches=%0d slope=%0.6f intercept=%0.6f status=%0d compute_cycles=%0d",n,status==2?0:(n+BATCH_SIZE-1)/BATCH_SIZE,real'(m)/65536.0,real'(b)/65536.0,status,cycles);
        $display("PROFILE cores=%0d banks=%0d points=%0d mode=%0d status=%0d cycles=%0d batches=%0d count=%0d load=%0d padding=%0d compute=%0d scheduling=%0d reduction=%0d numerators=%0d division=%0d store=%0d finish=%0d input_reads=%0d output_writes=%0d useful_slots=%0d read_latency_checks=%0d",NUM_CORES,NUM_BANKS,n,mode,status,cycles,batch_count,count_cycles,load_cycles,pad_cycles,compute,schedule_cycles,reduce_cycles,numerator_cycles,division_cycles,store_cycles,finish_cycles,reads,writes,useful_slots,latency_checks);
    endtask

    initial begin
        int sizes[0:16];
        int modes[0:16];
        int cases;
        repeat (3) @(negedge clk); rst_n=1;
        if (NUM_BANKS < 1 || NUM_BANKS > NUM_CORES || (NUM_CORES % NUM_BANKS) != 0)
            $fatal(1,"NUM_BANKS must divide NUM_CORES");
        if (MAX_POINTS != 1024) $fatal(1,"profiler requires MAX_POINTS=1024");
        if ($value$plusargs("POINTS=%d",requested)) begin
            if (requested<2 || requested>MAX_POINTS) $fatal(1,"invalid POINTS");
            cases=1; sizes[0]=requested; modes[0]=0;
        end else begin
            cases=17;
            sizes='{2,15,16,17,100,256,1024,17,17,17,17,BATCH_SIZE-1,BATCH_SIZE,BATCH_SIZE+1,0,1,MAX_POINTS+1};
            modes='{0,0,0,0,0,0,0,1,2,3,4,2,1,2,0,0,0};
        end
        for (int i=0;i<cases;i++) run_case(sizes[i],modes[i]);
        if (cases==17) $display("ALL REGRESSION TESTS PASSED");
        $finish;
    end
endmodule
