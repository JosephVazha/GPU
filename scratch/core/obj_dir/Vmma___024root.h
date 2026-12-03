// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vmma.h for the primary calling header

#ifndef VERILATED_VMMA___024ROOT_H_
#define VERILATED_VMMA___024ROOT_H_  // guard

#include "verilated.h"


class Vmma__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vmma___024root final {
  public:

    // DESIGN-SPECIFIC STATE
    VL_IN8(clk,0,0);
    VL_IN8(rst,0,0);
    VL_IN8(start,0,0);
    VL_OUT8(done,0,0);
    VL_IN8(a00,7,0);
    VL_IN8(a01,7,0);
    VL_IN8(a10,7,0);
    VL_IN8(a11,7,0);
    VL_IN8(b00,7,0);
    VL_IN8(b01,7,0);
    VL_IN8(b10,7,0);
    VL_IN8(b11,7,0);
    CData/*0:0*/ __Vtrigprevexpr___TOP__clk__0;
    CData/*0:0*/ __Vtrigprevexpr___TOP__rst__0;
    CData/*0:0*/ __Vtrigprevexpr___TOP__start__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__a00__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__a01__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__a10__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__a11__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__b00__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__b01__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__b10__0;
    CData/*7:0*/ __Vtrigprevexpr___TOP__b11__0;
    CData/*0:0*/ __VicoDidInit;
    CData/*0:0*/ __Vtrigprevexpr___TOP__clk__1;
    VL_IN(c00,31,0);
    VL_IN(c01,31,0);
    VL_IN(c10,31,0);
    VL_IN(c11,31,0);
    VL_OUT(d00,31,0);
    VL_OUT(d01,31,0);
    VL_OUT(d10,31,0);
    VL_OUT(d11,31,0);
    IData/*31:0*/ __Vtrigprevexpr___TOP__c00__0;
    IData/*31:0*/ __Vtrigprevexpr___TOP__c01__0;
    IData/*31:0*/ __Vtrigprevexpr___TOP__c10__0;
    IData/*31:0*/ __Vtrigprevexpr___TOP__c11__0;
    VlUnpacked<QData/*63:0*/, 1> __VstlTriggered;
    VlUnpacked<QData/*63:0*/, 2> __VicoTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VactTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VnbaTriggered;

    // INTERNAL VARIABLES
    Vmma__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    Vmma___024root(Vmma__Syms* symsp, const char* namep);
    ~Vmma___024root();
    VL_UNCOPYABLE(Vmma___024root);

    // INTERNAL METHODS
};


#endif  // guard
