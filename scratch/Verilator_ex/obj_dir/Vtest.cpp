// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vtest__pch.h"

//============================================================
// Constructors

Vtest::Vtest(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vtest__Syms(contextp(), _vcname__, this)}
    , m_evalLoop{*this, /*convergeLimit:*/ 10000}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

Vtest::Vtest(const char* _vcname__)
    : Vtest(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vtest::~Vtest() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vtest___024root___eval_debug_assertions(Vtest___024root* vlSelf);
#endif  // VL_DEBUG
VL_ATTR_COLD void Vtest___024root___eval_static(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_initial(Vtest___024root* vlSelf);
VL_ATTR_COLD bool Vtest___024root___eval_stl(Vtest___024root* vlSelf, CData/*0:0*/ firstIteration);
void Vtest___024root___eval_sample(Vtest___024root* vlSelf);
bool Vtest___024root___eval_ico(Vtest___024root* vlSelf, CData/*0:0*/ firstIteration);
bool Vtest___024root___eval_act(Vtest___024root* vlSelf);
bool Vtest___024root___eval_inact(Vtest___024root* vlSelf);
bool Vtest___024root___eval_nba(Vtest___024root* vlSelf);
bool Vtest___024root___eval_obs(Vtest___024root* vlSelf);
bool Vtest___024root___eval_react(Vtest___024root* vlSelf);
void Vtest___024root___eval_postponed(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_final(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_dump_triggers__stl(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_dump_triggers__ico(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_dump_triggers__act(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_dump_triggers__nba(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_dump_triggers__obs(Vtest___024root* vlSelf);
VL_ATTR_COLD void Vtest___024root___eval_dump_triggers__react(Vtest___024root* vlSelf);

void Vtest::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vtest::eval_step\n"); );
    m_evalLoop.eval();
}

void Vtest::evalBegin() {
#ifdef VL_DEBUG
    // Debug assertions
    Vtest___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
}

void Vtest::evalEnd() {
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

void Vtest::evalStatic() {
    Vtest___024root___eval_static(&(vlSymsp->TOP));
}

void Vtest::evalInitial() {
    Vtest___024root___eval_initial(&(vlSymsp->TOP));
}

bool Vtest::evalStl(bool firstIteration) {
    return Vtest___024root___eval_stl(&(vlSymsp->TOP), firstIteration);
}

void Vtest::evalSample() {
    Vtest___024root___eval_sample(&(vlSymsp->TOP));
}

bool Vtest::evalIco(bool firstIteration) {
    return Vtest___024root___eval_ico(&(vlSymsp->TOP), firstIteration);
}

bool Vtest::evalAct() {
    return Vtest___024root___eval_act(&(vlSymsp->TOP));
}

bool Vtest::evalInact() {
    return Vtest___024root___eval_inact(&(vlSymsp->TOP));
}

bool Vtest::evalNba() {
    return Vtest___024root___eval_nba(&(vlSymsp->TOP));
}

bool Vtest::evalObs() {
    return Vtest___024root___eval_obs(&(vlSymsp->TOP));
}

bool Vtest::evalReact() {
    return Vtest___024root___eval_react(&(vlSymsp->TOP));
}

void Vtest::evalPostponed() {
    Vtest___024root___eval_postponed(&(vlSymsp->TOP));
}

void Vtest::evalFinal() {
    Vtest___024root___eval_final(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vtest::dumpTriggersStl() {
    Vtest___024root___eval_dump_triggers__stl(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vtest::dumpTriggersIco() {
    Vtest___024root___eval_dump_triggers__ico(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vtest::dumpTriggersAct() {
    Vtest___024root___eval_dump_triggers__act(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vtest::dumpTriggersNba() {
    Vtest___024root___eval_dump_triggers__nba(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vtest::dumpTriggersObs() {
    Vtest___024root___eval_dump_triggers__obs(&(vlSymsp->TOP));
}

VL_ATTR_COLD void Vtest::dumpTriggersReact() {
    Vtest___024root___eval_dump_triggers__react(&(vlSymsp->TOP));
}

//============================================================
// Events and timing
bool Vtest::eventsPending() { return false; }

uint64_t Vtest::nextTimeSlot() {
    VL_FATAL_MT(__FILE__, __LINE__, "", "No delays in the design");
    return 0;
}

//============================================================
// Utilities

const char* Vtest::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

VL_ATTR_COLD void Vtest::final() {
    contextp()->executingFinal(true);
    evalFinal();
    contextp()->executingFinal(false);
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vtest::hierName() const { return vlSymsp->name(); }
const char* Vtest::modelName() const { return "Vtest"; }
unsigned Vtest::threads() const { return 1; }
void Vtest::prepareClone() const { contextp()->prepareClone(); }
void Vtest::atClone() const {
    contextp()->threadPoolpOnClone();
}
