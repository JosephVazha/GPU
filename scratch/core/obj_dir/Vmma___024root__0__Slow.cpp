// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vmma.h for the primary calling header

#include "Vmma__pch.h"

VL_ATTR_COLD void Vmma___024root___eval_static(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_static\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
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
    vlSelfRef.__Vtrigprevexpr___TOP__clk__1 = vlSelfRef.clk;
}

VL_ATTR_COLD void Vmma___024root___eval_initial(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_initial\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

VL_ATTR_COLD bool Vmma___024root___eval_stl(Vmma___024root* vlSelf, CData/*0:0*/ firstIteration) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_stl\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VstlTriggered[0U]) 
                                     | (IData)((IData)(firstIteration)));
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vmma___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
    }
#endif
    return (0U);
}

VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__stl(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_dump_triggers__stl\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
#ifdef VL_DEBUG
    Vmma___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
#endif
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__ico(const VlUnpacked<QData/*63:0*/, 2> &triggers, const std::string &tag);
#endif  // VL_DEBUG

VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__ico(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_dump_triggers__ico\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
#ifdef VL_DEBUG
    Vmma___024root___dump_triggers__ico(vlSelfRef.__VicoTriggered, "ico"s);
#endif
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__act(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_dump_triggers__act\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
#ifdef VL_DEBUG
    Vmma___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
}

VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__nba(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_dump_triggers__nba\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
#ifdef VL_DEBUG
    Vmma___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
}

VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__obs(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_dump_triggers__obs\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__react(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_dump_triggers__react\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

VL_ATTR_COLD void Vmma___024root___eval_final(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___eval_final\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

VL_ATTR_COLD bool Vmma___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(Vmma___024root___trigger_anySet__stl(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD bool Vmma___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___trigger_anySet__stl\n"); );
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

bool Vmma___024root___trigger_anySet__ico(const VlUnpacked<QData/*63:0*/, 2> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__ico(const VlUnpacked<QData/*63:0*/, 2> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___dump_triggers__ico\n"); );
    // Body
    if ((1U & (~ (IData)(Vmma___024root___trigger_anySet__ico(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: @( clk)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 1U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 1 is active: @( rst)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 2U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 2 is active: @( start)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 3U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 3 is active: @( a00)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 4U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 4 is active: @( a01)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 5U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 5 is active: @( a10)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 6U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 6 is active: @( a11)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 7U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 7 is active: @( b00)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 8U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 8 is active: @( b01)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 9U)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 9 is active: @( b10)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 0x0000000aU)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 10 is active: @( b11)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 0x0000000bU)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 11 is active: @( c00)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 0x0000000cU)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 12 is active: @( c01)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 0x0000000dU)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 13 is active: @( c10)\n");
    }
    if ((1U & (IData)((triggers[0U] >> 0x0000000eU)))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 14 is active: @( c11)\n");
    }
    if ((1U & (IData)(triggers[1U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 64 is active: Internal 'ico' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

bool Vmma___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void Vmma___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(Vmma___024root___trigger_anySet__act(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: @(posedge clk)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vmma___024root___ctor_var_reset(Vmma___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vmma___024root___ctor_var_reset\n"); );
    Vmma__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->vlNamep);
    vlSelf->clk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16707436170211756652ull);
    vlSelf->rst = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18209466448985614591ull);
    vlSelf->start = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9867861323841650631ull);
    vlSelf->done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10296494685231209730ull);
    vlSelf->a00 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 8488150198654393017ull);
    vlSelf->a01 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4045769853592923025ull);
    vlSelf->a10 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4942205671202721281ull);
    vlSelf->a11 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 5263312398584485408ull);
    vlSelf->b00 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 9622269029040842801ull);
    vlSelf->b01 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 47704135279670807ull);
    vlSelf->b10 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15140739210359568334ull);
    vlSelf->b11 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 5856559541728353947ull);
    vlSelf->c00 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7022235423855613906ull);
    vlSelf->c01 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7362001346921410948ull);
    vlSelf->c10 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 5112652809076934103ull);
    vlSelf->c11 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4085026105499164931ull);
    vlSelf->d00 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6842253361037637734ull);
    vlSelf->d01 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 247341782373778255ull);
    vlSelf->d10 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3967265206820352905ull);
    vlSelf->d11 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1312500137953461242ull);
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VstlTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        vlSelf->__VicoTriggered[__Vi0] = 0;
    }
    vlSelf->__Vtrigprevexpr___TOP__clk__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__rst__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__start__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__a00__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__a01__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__a10__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__a11__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__b00__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__b01__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__b10__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__b11__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__c00__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__c01__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__c10__0 = 0;
    vlSelf->__Vtrigprevexpr___TOP__c11__0 = 0;
    vlSelf->__VicoDidInit = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VactTriggered[__Vi0] = 0;
    }
    vlSelf->__Vtrigprevexpr___TOP__clk__1 = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VnbaTriggered[__Vi0] = 0;
    }
}
