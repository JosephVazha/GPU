// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table internal header
//
// Internal details; most calling programs do not need this header,
// unless using verilator public meta comments.

#ifndef VERILATED_VMMA__SYMS_H_
#define VERILATED_VMMA__SYMS_H_  // guard

#include "verilated.h"

// INCLUDE MODEL CLASS

#include "Vmma.h"

// INCLUDE MODULE CLASSES
#include "Vmma___024root.h"

// SYMS CLASS (contains all model state)
class alignas(VL_CACHE_LINE_BYTES) Vmma__Syms final : public VerilatedSyms {
  public:
    // INTERNAL STATE
    Vmma* const __Vm_modelp;
    VlDeleter __Vm_deleter;
    bool& __Vm_didInit;

    // MODULE INSTANCE STATE
    Vmma___024root                 TOP;

    // CONSTRUCTORS
    Vmma__Syms(VerilatedContext* contextp, const char* namep, Vmma* modelp);
    ~Vmma__Syms();

    // METHODS
    const char* name() const { return TOP.vlNamep; }
};

#endif  // guard
