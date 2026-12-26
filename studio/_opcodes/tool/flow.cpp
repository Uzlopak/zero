// What the kernels flow_*/ must leave in their slots, for x = the lane number (a[0..7]). All run on request only: a jump
// that does something else than expected can hang the GPU.
#include "probe.hpp"

namespace zero::opcodes {
namespace {
using Lane=std::function<uint32_t(uint32_t x)>;

Probe lane(const char* name, uint32_t slot, Lane value) {
  return {name,slot,8,[value](const Inputs& in, uint32_t, uint32_t* out) {
    for (size_t i=0;i<8;++i) out[i]=value(in.a[i]);
  }};
}
Family family(const char* name, std::vector<Probe> probes) {
  Inputs in{std::vector<uint32_t>(64,0),std::vector<uint32_t>(32,0)};
  for (uint32_t i=0;i<8;++i) in.a[i]=i;
  return {name,1,256,std::move(in),std::move(probes),true};
}

// do { ++turns; if (turns>x) break; ++passed; if (turns==3) continue; sum+=x; } while (turns<6);
struct Loop { uint32_t turns=0, passed=0, sum=0; };
Loop loop(uint32_t x) {
  Loop l;
  do {
    if (++l.turns>x) break;
    ++l.passed;
    if (l.turns==3) continue;
    l.sum+=x;
  } while (l.turns<6);
  return l;
}
}

std::vector<Family> flow_families() {
  const Lane next=[](uint32_t x) { return x+1; };
  const Lane one=[](uint32_t) { return 1u; };
  const Lane odd_skips=[](uint32_t x) { return x&1?1u:101u; };
  return {
    family("flow_nop",{lane("nop",0,next)}),
    family("flow_sendc",{lane("sendc.ugm",0,next)}),
    family("flow_if",{
      lane("if else",0,[](uint32_t x) { return x<4?x+1:x+113; }),
      lane("nested if",1,[](uint32_t x) { return x&1?(x<4?8u:5u):0u; }),
      lane("if, no lane",2,[](uint32_t) { return 9u; }),
      lane("if, all lanes",3,[](uint32_t) { return 8u; })}),
    family("flow_loop",{
      lane("while turns",0,[](uint32_t x) { return loop(x).turns; }),
      lane("break",1,[](uint32_t x) { return loop(x).passed; }),
      lane("cont",2,[](uint32_t x) { return loop(x).sum; }),
      lane("after loop",3,one)}),
    family("flow_goto",{
      lane("goto, join",0,[](uint32_t x) { return x&1?1005u:1105u; }),
      lane("goto, all",1,[](uint32_t) { return 5u; }),
      lane("goto.b",2,next)}),
    family("flow_call",{lane("call, ret",0,[](uint32_t x) { return x<4?21u:14u; })}),
    family("flow_halt",{
      lane("halt",0,[](uint32_t x) { return x&1?1u:101u; }),
      lane("after halt",1,one)}),
    family("flow_calla",{lane("calla, ret",0,[](uint32_t) { return 7u; })}),
    family("flow_brd",{
      lane("brd",0,one),
      lane("brd, no lane",1,[](uint32_t) { return 101u; }),
      lane("brd, odd",2,odd_skips),
      lane("brc",3,one),
      lane("brc, odd",4,odd_skips),
      lane("after brc",5,one)}),
    family("flow_sync_host",{lane("sync.host",0,next)}),
    family("flow_movi",{lane("movi",0,[](uint32_t x) { return 7-x; })}),
    family("flow_jmpi",{
      lane("jmpi",0,one),
      lane("jmpi, false",1,[](uint32_t) { return 101u; }),
      lane("jmpi, back",2,[](uint32_t) { return 5u; })}),
  };
}
}
