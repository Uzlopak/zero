// What the kernels flow_*/ must leave in their slots, for x = the lane number (a[0..7]). All run on request only: a jump
// that does something else than expected can hang the GPU.
#include "probe.hpp"
#include <bit>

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

// 1,000 rounds a slot with one wait left out: a read that overtakes its write gives a smaller sum. Slots 0, 7 and 8 to 15
// have no jump between the write and the read, 8 to 15 with 1, 2, 3, 4, 5, 6, 8 and 10 instructions between them.
Family wait_jump() {
  const Lane fresh=[](uint32_t) { return 500500u; };       // this round's write
  const Lane last=[](uint32_t) { return 499500u; };        // the last round's write, behind a jump back
  const Lane last_float=[](uint32_t) { return std::bit_cast<uint32_t>(499500.0f); };
  std::vector<Probe> probes{lane("no jump",0,fresh),lane("jmpi back",1,last),lane("jmpi back, float",2,last_float),
      lane("jmpi back, float to int",3,last),lane("while back",4,last),lane("jmpi forward",5,fresh),
      lane("goto forward",6,fresh),lane("no jump, float to int",7,fresh)};
  uint32_t slot=8;
  for (const char* name:{"1 between","2 between","3 between","4 between","5 between","6 between","8 between","10 between"})
    probes.push_back(lane(name,slot++,fresh));
  Family probe=family("wait_jump",std::move(probes));
  probe.thread_bytes=512;
  return probe;
}

// A flag written by `cmp` and read as a register. Each slot counts, over 1,000 rounds whose flag value changes every round,
// the rounds in which the read did not give this round's value. 0: the read is right.
Family flag_read() {
  const Lane none=[](uint32_t) { return 0u; };
  std::vector<Probe> probes;
  uint32_t slot=0;
  for (const char* name:{"no wait","A@1","I@1","sync.nop","1 between","2 between","4 between","6 between","10 between",
                         "float cmp","cmp of 1 lane","cmp of 16 lanes","predicate","or after cmp","or 4 behind","or, I@1"})
    probes.push_back(lane(name,slot++,none));
  Family probe=family("flag_read",std::move(probes));
  probe.thread_bytes=512;
  return probe;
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
    wait_jump(),
    flag_read(),
  };
}
}
