
#include "Vmma.h"
#include "verilated.h"

#include <iostream>
#include <cstdint>

int main(int argc, char** argv) {

    VerilatedContext* context = new VerilatedContext;
    context->commandArgs(argc, argv);

    Vmma* dut = new Vmma{context};

    // Clock initialization
    dut->clk = 0;
    dut->rst = 1;
    dut->start = 0;

    // Initialize inputs
    dut->a00 = 0;
    dut->a01 = 0;
    dut->a10 = 0;
    dut->a11 = 0;

    dut->b00 = 0;
    dut->b01 = 0;
    dut->b10 = 0;
    dut->b11 = 0;

    dut->c00 = 0;
    dut->c01 = 0;
    dut->c10 = 0;
    dut->c11 = 0;

    // Reset
    dut->eval();

    dut->clk = 1;
    dut->eval();

    dut->clk = 0;
    dut->rst = 0;
    dut->eval();

    // Matrix A = [1 2]
    //            [3 4]

    dut->a00 = 1;
    dut->a01 = 2;
    dut->a10 = 3;
    dut->a11 = 4;

    // Matrix B = [5 6]
    //            [7 8]

    dut->b00 = 5;
    dut->b01 = 6;
    dut->b10 = 7;
    dut->b11 = 8;

    // Matrix C = [10 20]
    //            [30 40]

    dut->c00 = 10;
    dut->c01 = 20;
    dut->c10 = 30;
    dut->c11 = 40;

    // Start computation
    dut->start = 1;

    // Rising clock edge
    dut->clk = 1;
    dut->eval();

    std::cout << "done = " << (int)dut->done << "\n";

    std::cout << "Output matrix D:\n";

    std::cout << dut->d00 << " " << dut->d01 << "\n";
    std::cout << dut->d10 << " " << dut->d11 << "\n";

    // Expected:
    // [ 29  42 ]
    // [ 73  92 ]

    bool pass =
        dut->d00 == 29 &&
        dut->d01 == 42 &&
        dut->d10 == 73 &&
        dut->d11 == 90 &&
        dut->done == 1;

    std::cout << (pass ? "TEST PASSED\n" : "TEST FAILED\n");

    dut->final();
    delete dut;
    delete context;

    return pass ? 0 : 1;
}

