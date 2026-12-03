// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vmma.h for the primary calling header

#include "Vmma__pch.h"

void Vmma___024root___eval_sample(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_sample\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

void Vmma___024root___eval_triggers_vec__ico(Vmma___024root* vlSelf);
#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__ico(const VlUnpacked<QData/*63:0*/, 2> &triggers, const std::string &tag);
#endif  // VL_DEBUG

bool Vmma___024root___eval_ico(Vmma___024root* vlSelf, CData/*0:0*/ firstIteration) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_ico\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VicoTriggered[1U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VicoTriggered[1U]) 
                                     | (IData)((IData)(firstIteration)));
    Vmma___024root___eval_triggers_vec__ico(vlSelf);
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vmma___024root___dump_triggers__ico(vlSelfRef.__VicoTriggered, "ico"s);
    }
#endif
    return (0U);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG
void Vmma___024root___trigger_orInto__act_vec_vec(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in);

bool Vmma___024root___eval_act(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_act\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    {
        // Inlined CFunc: _eval_triggers_vec__act
        vlSelfRef.__VactTriggered[0U] = (QData)((IData)(
                                                        ((IData)(vlSelfRef.clk) 
                                                         & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__clk__1)))));
        vlSelfRef.__Vtrigprevexpr___TOP__clk__1 = vlSelfRef.clk;
    }
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vmma___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
    Vmma___024root___trigger_orInto__act_vec_vec(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    return (0U);
}

bool Vmma___024root___eval_inact(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_inact\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    return (0U);
}

bool Vmma___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);
void Vmma___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out);

bool Vmma___024root___eval_nba(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_nba\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = Vmma___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        {
            // Inlined CFunc: _eval_body__nba
            if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
                {
                    // Inlined CFunc: _nba_sequent__TOP__0
                    if (vlSelfRef.rst) {
                        vlSelfRef.done = 0U;
                        vlSelfRef.d00 = 0U;
                        vlSelfRef.d01 = 0U;
                        vlSelfRef.d10 = 0U;
                        vlSelfRef.d11 = 0U;
                    } else {
                        vlSelfRef.done = 0U;
                        if (vlSelfRef.start) {
                            vlSelfRef.done = 1U;
                            vlSelfRef.d00 = (VL_MULS_III(32, 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a00)), 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b00))) 
                                             + (vlSelfRef.c00 
                                                + VL_MULS_III(32, 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a01)), 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b10)))));
                            vlSelfRef.d01 = (VL_MULS_III(32, 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a00)), 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b01))) 
                                             + (vlSelfRef.c01 
                                                + VL_MULS_III(32, 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a01)), 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b11)))));
                            vlSelfRef.d10 = (VL_MULS_III(32, 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b00)), 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a10))) 
                                             + (vlSelfRef.c10 
                                                + VL_MULS_III(32, 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b10)), 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a11)))));
                            vlSelfRef.d11 = (VL_MULS_III(32, 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b01)), 
                                                         VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a10))) 
                                             + (vlSelfRef.c11 
                                                + VL_MULS_III(32, 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.b11)), 
                                                              VL_EXTENDS_II(32,8, (IData)(vlSelfRef.a11)))));
                        }
                    }
                }
            }
        }
        Vmma___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

bool Vmma___024root___eval_obs(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_obs\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    return (0U);
}

bool Vmma___024root___eval_react(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_react\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    return (0U);
}

void Vmma___024root___eval_postponed(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_postponed\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

void Vmma___024root___eval_triggers_vec__ico(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_triggers_vec__ico\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VicoTriggered[0U] = (QData)((IData)(
                                                    ((((((vlSelfRef.c11 
                                                          != vlSelfRef.__Vtrigprevexpr___TOP__c11__0) 
                                                         << 6U) 
                                                        | (((vlSelfRef.c10 
                                                             != vlSelfRef.__Vtrigprevexpr___TOP__c10__0) 
                                                            << 5U) 
                                                           | ((vlSelfRef.c01 
                                                               != vlSelfRef.__Vtrigprevexpr___TOP__c01__0) 
                                                              << 4U))) 
                                                       | ((((vlSelfRef.c00 
                                                             != vlSelfRef.__Vtrigprevexpr___TOP__c00__0) 
                                                            << 3U) 
                                                           | (((IData)(vlSelfRef.b11) 
                                                               != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__b11__0)) 
                                                              << 2U)) 
                                                          | ((((IData)(vlSelfRef.b10) 
                                                               != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__b10__0)) 
                                                              << 1U) 
                                                             | ((IData)(vlSelfRef.b01) 
                                                                != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__b01__0))))) 
                                                      << 8U) 
                                                     | (((((((IData)(vlSelfRef.b00) 
                                                             != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__b00__0)) 
                                                            << 3U) 
                                                           | (((IData)(vlSelfRef.a11) 
                                                               != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__a11__0)) 
                                                              << 2U)) 
                                                          | ((((IData)(vlSelfRef.a10) 
                                                               != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__a10__0)) 
                                                              << 1U) 
                                                             | ((IData)(vlSelfRef.a01) 
                                                                != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__a01__0)))) 
                                                         << 4U) 
                                                        | (((((IData)(vlSelfRef.a00) 
                                                              != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__a00__0)) 
                                                             << 3U) 
                                                            | (((IData)(vlSelfRef.start) 
                                                                != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__start__0)) 
                                                               << 2U)) 
                                                           | ((((IData)(vlSelfRef.rst) 
                                                                != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__rst__0)) 
                                                               << 1U) 
                                                              | ((IData)(vlSelfRef.clk) 
                                                                 != (IData)(vlSelfRef.__Vtrigprevexpr___TOP__clk__0))))))));
    vlSelfRef.__Vtrigprevexpr___TOP__clk__0 = vlSelfRef.clk;
    vlSelfRef.__Vtrigprevexpr___TOP__rst__0 = vlSelfRef.rst;
    vlSelfRef.__Vtrigprevexpr___TOP__start__0 = vlSelfRef.start;
    vlSelfRef.__Vtrigprevexpr___TOP__a00__0 = vlSelfRef.a00;
    vlSelfRef.__Vtrigprevexpr___TOP__a01__0 = vlSelfRef.a01;
    vlSelfRef.__Vtrigprevexpr___TOP__a10__0 = vlSelfRef.a10;
    vlSelfRef.__Vtrigprevexpr___TOP__a11__0 = vlSelfRef.a11;
    vlSelfRef.__Vtrigprevexpr___TOP__b00__0 = vlSelfRef.b00;
    vlSelfRef.__Vtrigprevexpr___TOP__b01__0 = vlSelfRef.b01;
    vlSelfRef.__Vtrigprevexpr___TOP__b10__0 = vlSelfRef.b10;
    vlSelfRef.__Vtrigprevexpr___TOP__b11__0 = vlSelfRef.b11;
    vlSelfRef.__Vtrigprevexpr___TOP__c00__0 = vlSelfRef.c00;
    vlSelfRef.__Vtrigprevexpr___TOP__c01__0 = vlSelfRef.c01;
    vlSelfRef.__Vtrigprevexpr___TOP__c10__0 = vlSelfRef.c10;
    vlSelfRef.__Vtrigprevexpr___TOP__c11__0 = vlSelfRef.c11;
    if (VL_UNLIKELY(((1U & (~ (IData)(vlSelfRef.__VicoDidInit)))))) {
        vlSelfRef.__VicoDidInit = 1U;
        vlSelfRef.__VicoTriggered[0U] = (1ULL | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (2ULL | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (4ULL | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (8ULL | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000010ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000020ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000040ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000080ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000100ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000200ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000400ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000000800ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000001000ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000002000ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
        vlSelfRef.__VicoTriggered[0U] = (0x0000000000004000ULL 
                                         | vlSelfRef.__VicoTriggered[0U]);
    }
}

bool Vmma___024root___trigger_anySet__ico(const VlUnpacked<QData/*63:0*/, 2> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___trigger_anySet__ico\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        if (in[n]) {
            return (1U);
        }
        n = ((IData)(1U) + n);
    } while ((2U > n));
    return (0U);
}

bool Vmma___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___trigger_anySet__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        if (in[n]) {
            return (1U);
        }
        n = ((IData)(1U) + n);
    } while ((1U > n));
    return (0U);
}

void Vmma___024root___trigger_orInto__act_vec_vec(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___trigger_orInto__act_vec_vec\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((0U >= n));
}

void Vmma___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

#ifdef VL_DEBUG
void Vmma___024root___eval_debug_assertions(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_debug_assertions\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if (VL_UNLIKELY(((vlSelfRef.clk & 0xfeU)))) {
        Verilated::overWidthError("clk");
    }
    if (VL_UNLIKELY(((vlSelfRef.rst & 0xfeU)))) {
        Verilated::overWidthError("rst");
    }
    if (VL_UNLIKELY(((vlSelfRef.start & 0xfeU)))) {
        Verilated::overWidthError("start");
    }
}
#endif  // VL_DEBUG
