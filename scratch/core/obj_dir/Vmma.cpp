// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vmma__pch.h"

//============================================================
// Constructors

Vmma::Vmma(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vmma__Syms(contextp(), _vcname__, this)}
    , m_evalLoop{*this, /*convergeLimit:*/ 10000}
    , clk{vlSymsp->TOP.clk}
    , rst{vlSymsp->TOP.rst}
    , start{vlSymsp->TOP.start}
    , done{vlSymsp->TOP.done}
    , a00{vlSymsp->TOP.a00}
    , a01{vlSymsp->TOP.a01}
    , a10{vlSymsp->TOP.a10}
    , a11{vlSymsp->TOP.a11}
    , b00{vlSymsp->TOP.b00}
    , b01{vlSymsp->TOP.b01}
    , b10{vlSymsp->TOP.b10}
    , b11{vlSymsp->TOP.b11}
    , c00{vlSymsp->TOP.c00}
    , c01{vlSymsp->TOP.c01}
    , c10{vlSymsp->TOP.c10}
    , c11{vlSymsp->TOP.c11}
    , d00{vlSymsp->TOP.d00}
    , d01{vlSymsp->TOP.d01}
    , d10{vlSymsp->TOP.d10}
    , d11{vlSymsp->TOP.d11}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

Vmma::Vmma(const char* _vcname__)
    : Vmma(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vmma::~Vmma() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vmma___024root___eval_debug_assertions(Vmma___024root* vlSelf);
#endif  // VL_DEBUG
VL_ATTR_COLD void Vmma___024root___eval_static(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_initial(Vmma___024root* vlSelf);
VL_ATTR_COLD bool Vmma___024root___eval_stl(Vmma___024root* vlSelf, CData/*0:0*/ firstIteration);
void Vmma___024root___eval_sample(Vmma___024root* vlSelf);
bool Vmma___024root___eval_ico(Vmma___024root* vlSelf, CData/*0:0*/ firstIteration);
bool Vmma___024root___eval_act(Vmma___024root* vlSelf);
bool Vmma___024root___eval_inact(Vmma___024root* vlSelf);
bool Vmma___024root___eval_nba(Vmma___024root* vlSelf);
bool Vmma___024root___eval_obs(Vmma___024root* vlSelf);
bool Vmma___024root___eval_react(Vmma___024root* vlSelf);
void Vmma___024root___eval_postponed(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_final(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__stl(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__ico(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__act(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__nba(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__obs(Vmma___024root* vlSelf);
VL_ATTR_COLD void Vmma___024root___eval_dump_triggers__react(Vmma___024root* vlSelf);

void Vmma::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vmma::eval_step\n"); );
    m_evalLoop.eval();
}

void Vmma::evalBegin() {
#ifdef VL_DEBUG
    // Debug assertions
    Vmma___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
}

void Vmma::evalEnd() {
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

void Vmma::evalStatic() {
    Vmma___024root___eval_static(&(vlSymsp->TOP));
}

void Vmma::evalInitial() {
    Vmma___024root___eval_initial(&(vlSymsp->TOP));
}

bool Vmma::evalStl(bool firstIteration) {
    return Vmma___024root___eval_stl(&(vlSymsp->TOP), firstIteration);
}

void Vmma::evalSample() {
    Vmma___024root___eval_sample(&(vlSymsp->TOP));
}

bool Vmma::evalIco(bool firstIteration) {
    return Vmma___024root___eval_ico(&(vlSymsp->TOP), firstIteration);
}

bool Vmma::evalAct() {
    return Vmma___024root___eval_act(&(vlSymsp->TOP));
}

bool Vmma::evalInact() {
    return Vmma___024root___eval_inact(&(vlSymsp->TOP));
}

bool Vmma::evalNba() {
    return Vmma___024root___eval_nba(&(vlSymsp->TOP));
}

bool Vmma::evalObs() {
    return Vmma___024root___eval_obs(&(vlSymsp->TOP));
}

bool Vmma::evalReact() {
    return Vmma___024root___eval_react(&(vlSymsp->TOP));
}

void Vmma::evalPostponed() {
    Vmma___024root___eval_postponed(&(vlSymsp->TOP));
}

void Vmma::evalFinal() {
    Vmma___024root___eval_final(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vmma::dumpTriggersStl() {
    Vmma___024root___eval_dump_triggers__stl(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vmma::dumpTriggersIco() {
    Vmma___024root___eval_dump_triggers__ico(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vmma::dumpTriggersAct() {
    Vmma___024root___eval_dump_triggers__act(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vmma::dumpTriggersNba() {
    Vmma___024root___eval_dump_triggers__nba(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vmma::dumpTriggersObs() {
    Vmma___024root___eval_dump_triggers__obs(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vmma::dumpTriggersReact() {
    Vmma___024root___eval_dump_triggers__react(&(vlSymsp->TOP));
}

//============================================================
// Events and timing
bool Vmma::eventsPending() { return false; }

uint64_t Vmma::nextTimeSlot() {
    VL_FATAL_MT(__FILE__, __LINE__, "", "No delays in the design");
    return 0;
}

//============================================================
// Utilities

const char* Vmma::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

VL_ATTR_COLD void Vmma::final() {
    contextp()->executingFinal(true);
    evalFinal();
    contextp()->executingFinal(false);
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vmma::hierName() const { return vlSymsp->name(); }
const char* Vmma::modelName() const { return "Vmma"; }
unsigned Vmma::threads() const { return 1; }
void Vmma::prepareClone() const { contextp()->prepareClone(); }
void Vmma::atClone() const {
    contextp()->threadPoolpOnClone();
}
