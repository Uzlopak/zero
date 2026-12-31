#include "core/test_support.hpp"
#include "check_latency.hpp"
#include <algorithm>
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_latency(program,AsmInfo{}));
}
std::string load(int token) { return "send.ugm (8|M0) r10 r11 null:0 0x0 0x02100500 {$"+std::to_string(token)+"}\n"; }
std::string work(int count) {
  std::string out;
  for (int i=0;i<count;++i) out+="add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n";
  return out;
}
const std::string back="(W&f0.0) jmpi L1\n";
std::string loop(const std::string& body) { return "L1:\n"+body+back; }
}

int main() {
  const auto once=scan(loop(load(1)+work(2)+"sync.nop null {$1.dst}\n"+work(20)));
  test_require(once.size()==1 && once[0].rule=="latency" && once[0].level==AsmLevel::speed && once[0].line==2 && once[0].other==5 &&
      once[0].message=="a load in a loop is waited for 2 instructions after it is asked for","waited for at once");
  test_require(scan(load(1)+work(2)+"sync.nop null {$1.dst}\n").empty(),"outside a loop");
  test_require(scan(loop(load(1)+work(20)+"sync.nop null {$1.dst}\n")).empty(),"asked for ahead");
  test_require(scan(loop("sync.nop null {$1.dst}\n"+work(20)+load(1))).size()==1,"asked for last, waited for at the top");
  test_require(scan(loop(work(20)+"sync.nop null {$1.dst}\n"+load(1))).size()==0,"asked for ahead across the back edge");
  test_require(scan(loop("dpas.8x8 (8|M0) r60:f r60:f r70:hf r80.0:hf {$2}\n"+load(1)+work(1)+"sync.nop null {$2.dst}\n"+work(1)+
      "sync.nop null {$1.dst}\n"+work(20))).empty(),"a matrix result is waited for in between: asked ahead");
  // A wait for local memory takes no time to speak of: it does not make the load one asked for ahead.
  const std::string local="send.slm (8|M0) r50 r51 null:0 0x0 0x02100500 {$3}\n";
  const auto between=scan(loop(load(1)+local+"sync.nop null {$3.dst}\n"+work(1)+"sync.nop null {$1.dst}\n"+work(20)));
  test_require(std::ranges::count(between,AsmLevel::speed,&Finding::level)==1,"only a local load is waited for in between");
  test_require(scan(loop(load(1)+work(15)+"sync.nop null {$1.dst}\n")).size()==1 && scan(loop(load(1)+work(16)+"sync.nop null {$1.dst}\n")).empty(),
      "sixteen instructions cover the address arithmetic of the next loads");
  const auto two=scan(loop(load(1)+load(2)+"sync.allwr\n"+work(20)));
  test_require(two.size()==1 && two[0].line==3 && two[0].message=="2 loads in a loop are waited for 0 instructions after they are asked for",
      "one finding for one wait");
  test_require(scan(loop(load(1)+work(1)+load(1)+work(20)+"sync.allwr\n")).size()==1,"the token taken again waits");
  test_require(scan(loop("send.ugm (8|M0) null r11 r12:1 0x0 0x02000504 {$1}\nsync.allwr\n"+work(9))).empty(),"a store");
  // Local memory answers in about 30 clocks, which twelve instructions cover: a place to look at.
  const auto near=scan(loop(local+"sync.nop null {$3.dst}\n"+work(20)));
  test_require(near.size()==1 && near[0].level==AsmLevel::report && near[0].line==2 && near[0].message==
      "loads from local memory in loops waited for within 12 instructions (the guide gives one about 30 clocks): 1. "
      "Load line>waiting line: 2>3","local memory waited for at once, and the line that waits");
  const std::string other="send.slm (8|M0) r52 r53 null:0 0x0 0x02100500 {$4}\n";
  const auto both=scan(loop(local+"sync.nop null {$3.dst}\n"+other+"sync.nop null {$4.dst}\n"+work(20)));
  test_require(both.size()==1 && both[0].line==2 && both[0].message.ends_with(": 2. Load line>waiting line: 2>3, 4>5"),
      "one finding a kernel that names every load");
  const auto shared=scan(loop(local+other+"sync.allwr\n"+work(20)));
  test_require(shared.size()==1 && shared[0].message.ends_with(": 2. Load line>waiting line: 2>4, 3>4"),
      "two loads of one wait are both named");
  test_require(scan(loop(local+work(11)+"sync.nop null {$3.dst}\n")).size()==1 &&
      scan(loop(local+work(12)+"sync.nop null {$3.dst}\n")).empty(),"twelve instructions cover local memory");
  test_require(scan(local+"sync.nop null {$3.dst}\n").empty(),"local memory outside a loop");
  // The wait behind the loop is met once, not on every round.
  test_require(scan(loop("sync.nop null {$1.dst}\n"+work(20)+load(1)+work(20))+"sync.allwr\n").empty(),"a wait after the loop");
  return 0;
}
