// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vmma.h for the primary calling header

#include "Vmma__pch.h"

void Vmma___024root___ctor_var_reset(Vmma___024root* vlSelf);

Vmma___024root::Vmma___024root(Vmma__Syms* symsp, const char* namep)
 {
    vlSymsp = symsp;
    vlNamep = strdup(namep);
    // Reset structure values
    Vmma___024root___ctor_var_reset(this);
}

Vmma___024root::~Vmma___024root() {
    VL_DO_DANGLING(std::free(const_cast<char*>(vlNamep)), vlNamep);
}
