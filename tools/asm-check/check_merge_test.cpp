#include "core/test_support.hpp"
#include "check_merge.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(decltype(&check_merge) rule, const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(rule(program,AsmInfo{}));
}
// d32x8t of the pointer in r10.
std::string load(int into) { return "(W) send.ugm (1|M0) r"+std::to_string(into)+" r10 null:0 0x0 0x0210C580 {$1}\n"; }
std::string advance(int bytes) {
  return "(W) addc (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud "+std::to_string(bytes)+":uw {AccWrEn}\n"
         "(W) add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud acc0.0<0;1,0>:ud\n";
}
const std::string kStore="(W) send.ugm (1|M0) null r10 r20:1 0x0 0x0200C584\n";
}

// A gather of d32 elements by sixteen lanes, the addresses in `from`; `wide` takes two a lane.
std::string gather(int into, int from, bool wide=false) {
  return "send.ugm (16|M0) r"+std::to_string(into)+" r"+std::to_string(from)+" null:0 0x0 "+(wide ? "0x04401500" : "0x04200500")+" {$1}\n";
}
std::string plus(int bytes) { return "add (16|M0) r12.0<1>:ud r10.0<1;1,0>:ud "+std::to_string(bytes)+":uw\n"; }

// A prefetch by eight lanes, the addresses `bytes` apart: a gather without a destination.
std::string ahead(int bytes) {
  return "(W) mov (8|M0) r4.0<1>:uw 0x76543210:v\n(W) mul (8|M0) r16.0<1>:ud r4.0<1;1,0>:uw "+std::to_string(bytes)+":uw\n"
      "(W) send.ugm (8|M0) null r16 null:0 0x0 0x02000500 {$5}\n";
}

int main() {
  const auto one=run(check_prefetch,ahead(4));
  test_require(one.size()==1 && one[0].line==3 && one[0].message==
      "lanes 4 bytes apart prefetch one cache line several times: one block prefetch asks once","lanes of one line");
  test_require(run(check_prefetch,ahead(64)).empty(),"a line a lane");
  const auto lanes=run(check_merge,gather(20,10)+plus(4)+gather(22,12));
  test_require(lanes.size()==1 && lanes[0].line==3 && lanes[0].other==1 && lanes[0].message==
      "this and the message of line 1 move neighbouring pieces: one of 8 bytes a lane does both","two gathers");
  test_require(run(check_merge,gather(20,10)+plus(8)+gather(22,12)).empty(),"a gap in every lane");
  test_require(run(check_merge,gather(20,10)+plus(8)+gather(22,12,true)).empty(),"a gap before two elements");
  test_require(run(check_merge,gather(20,10)+plus(4)+gather(30,12)).empty(),"gathers into registers apart");
  test_require(run(check_merge,gather(20,10)+plus(4)+"mov (16|M0) r10.0<1>:ud r40.0<1;1,0>:ud\n"+gather(22,12)).size()==1,
      "the first address register reused");
  test_require(run(check_merge,gather(20,10)+"mov (16|M0) r12.0<1>:ud r14.0<1;1,0>:ud\n"+gather(22,12)).empty(),"other addresses");
  const auto two=run(check_merge,load(20)+advance(32)+load(21));
  test_require(two.size()==1 && two[0].rule=="merge" && two[0].level==AsmLevel::speed && two[0].line==4 && two[0].other==1,
      "two loads of neighbouring pieces into neighbouring registers");
  const auto other=run(check_merge,load(20)+"(W) add (1|M0) r11.0<1>:ud r10.0<0;1,0>:ud 32:uw\n"
      "(W) send.ugm (1|M0) r21 r11 null:0 0x0 0x0210C580 {$2}\n");
  test_require(other.size()==1,"a second address register");
  test_require(run(check_merge,load(20)+advance(64)+load(21)).empty(),"a gap");
  test_require(run(check_merge,load(20)+advance(32)+load(30)).empty(),"registers apart");
  test_require(run(check_merge,load(20)+advance(32)+"L1:\n"+load(21)).empty(),"a jump may enter between them");
  test_require(run(check_merge,load(20)+advance(32)+kStore+load(21)).empty(),"a store may change the memory");
  const auto stores=run(check_merge,kStore+advance(32)+"(W) send.ugm (1|M0) null r10 r21:1 0x0 0x0200C584\n");
  test_require(stores.size()==1,"two stores");

  const auto again=run(check_reload,kStore+load(30));
  test_require(again.size()==1 && again[0].rule=="reload" && again[0].line==2 && again[0].other==1,"reads what it just wrote");
  test_require(run(check_reload,kStore+advance(32)+load(30)).empty(),"the next piece");
  // A gather of what the thread just scattered, its addresses untouched.
  const std::string scatter="send.slm (8|M0) null r30 r40:1 0x0 0x02000504\n";
  const std::string gather="send.slm (8|M0) r50 r30 null:0 0x0 0x02100500 {$3}\n";
  test_require(run(check_reload,scatter+gather).size()==1,"reads its own lanes back");
  test_require(run(check_reload,scatter+"(W) sync.bar null\n"+gather).empty(),"others may have written by then");
  test_require(run(check_reload,scatter+"add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 32:uw\n"+gather).empty(),"other addresses");

  // A prefetch is a load without a destination.
  const std::string fetch="(W) send.ugm (1|M0) null r10 null:0 0x0 0x0200C580\n";
  const auto late=run(check_prefetch,fetch+load(20));
  test_require(late.size()==1 && late[0].rule=="prefetch" && late[0].level==AsmLevel::speed && late[0].line==2,"too late");
  const auto fenced=run(check_prefetch,fetch+"(W) sync.bar null\n"+load(20));
  test_require(fenced.size()==1 && fenced[0].message.find("fence")!=std::string::npos,"flushed");
  test_require(run(check_prefetch,fetch+advance(32)+fetch).size()==1,"twice the same cache line");
  test_require(run(check_prefetch,fetch+advance(64)+fetch).empty(),"the next line");
  std::string work;
  for (int i=0;i<20;++i) work+="add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r61.0<1;1,0>:f\n";
  test_require(run(check_prefetch,fetch+work+load(20)).empty(),"far enough ahead");

  // The surface is part of where a message goes: a0.0 written in between is another one, and so is a flat address.
  const std::string other_surface="(W) mov (1|M0) a0.0<1>:ud r7.2<0;1,0>:d\n";
  const std::string bss="send.ugm (8|M0) null r10 null:0 a0.0 0x22000900 {$9}\n";
  const std::string flat="send.ugm (8|M0) null r10 null:0 0x0 0x04000980 {$1}\n";
  test_require(run(check_prefetch,bss+bss).size()==1,"twice the same line of one surface");
  test_require(run(check_prefetch,bss+other_surface+bss).empty(),"the same offset of another surface");
  test_require(run(check_prefetch,flat+bss).empty(),"a flat address and a surface");
  test_require(run(check_prefetch,other_surface+bss+other_surface+bss).size()==1,"the same surface set again");
  test_require(run(check_prefetch,bss+"(W) add (1|M0) a0.0<1>:ud a0.0<0;1,0>:ud 64:uw\n"+bss).empty(),"a surface moved on");
  const std::string from="send.ugm (16|M0) r20 r10 null:0 a0.0 0x24200500 {$1}\n";
  const std::string next="send.ugm (16|M0) r22 r12 null:0 a0.0 0x24200500 {$2}\n";
  test_require(run(check_merge,from+plus(4)+next).size()==1,"two gathers of one surface");
  test_require(run(check_merge,from+plus(4)+other_surface+next).empty(),"gathers of two surfaces");
  const std::string put="send.ugm (8|M0) null r30 r40:1 a0.0 0x22000504\n";
  const std::string get="send.ugm (8|M0) r50 r30 null:0 a0.0 0x22100500 {$3}\n";
  test_require(run(check_reload,put+get).size()==1,"reads its own lanes back from a surface");
  test_require(run(check_reload,put+other_surface+get).empty(),"the same offsets of another surface");
  return 0;
}
