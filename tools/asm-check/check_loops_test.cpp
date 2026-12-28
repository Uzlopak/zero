#include "core/test_support.hpp"
#include "check_loops.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(decltype(&check_unroll) rule, const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(rule(program,AsmInfo{}));
}
std::string loop(const std::string& body) { return "L1:\n"+body+"(W&f0.0) jmpi L1\n"; }
const std::string kAdd="add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n";
const std::string kLoad="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0210C580 {$1}\n";
std::string advance(int bytes) { return "(W) add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud "+std::to_string(bytes)+":uw\n"; }
}

int main() {
  const auto tiny=run(check_unroll,loop(kAdd+kAdd));
  test_require(tiny.size()==1 && tiny[0].rule=="unroll" && tiny[0].level==AsmLevel::report && tiny[0].line==2,"two adds a round");
  std::string body;
  for (int i=0;i<8;++i) body+=kAdd;
  test_require(run(check_unroll,loop(body)).empty(),"eight adds");

  const auto edge=run(check_edges,loop("(W&f1.0) send.ugm (8|M0) r19 r20 null:0 0x0 0x04100580 {$5}\n"));
  test_require(edge.size()==1 && edge[0].rule=="edges" && edge[0].level==AsmLevel::report,"a predicated gather a round");
  test_require(run(check_edges,loop(kLoad)).empty(),"not predicated");

  const auto split=run(check_diverge,"(f0.0) goto (8|M0) L1 L1\n"+kAdd+"L1:\njoin (8|M0) L2\nL2:\n");
  test_require(split.size()==1 && split[0].rule=="diverge" && split[0].level==AsmLevel::report,"a goto on a flag");
  const auto leave=run(check_diverge,"L1:\n(f0.0) break (8|M0) L2 L2\n(f0.1) cont (8|M0) L2 L2\n"+kAdd+"L2:\n(f1.0) while (8|M0) L1\n");
  test_require(leave.size()==3 && leave[0].level==AsmLevel::report && leave[2].message==
      "lanes that leave this loop early idle until the last one is done","lanes leave a loop at different times");
  test_require(run(check_diverge,"L1:\n"+kAdd+"(W&f0.0) while (1|M0) L1\n").empty(),"one lane counts the rounds");
  test_require(run(check_diverge,"L1:\n"+kAdd+"while (8|M0) L1\n").empty(),"all lanes leave together");

  const auto stride=run(check_stride,loop(kLoad+advance(4096)));
  test_require(stride.size()==1 && stride[0].rule=="stride" && stride[0].level==AsmLevel::report && stride[0].line==3,
      "a row every 4096 bytes");
  test_require(run(check_stride,loop(kLoad+advance(4160))).empty(),"4160 bytes");
  test_require(run(check_stride,loop(kAdd+advance(4096))).empty(),"no address");
  // Scratch memory has no cache sets, and an address rebuilt every round does not move.
  const std::string slm="(W) send.slm (1|M0) r20 r10 null:0 0x0 0x0210C500 {$1}\n";
  test_require(run(check_stride,loop(slm+advance(4096))).empty(),"SLM");
  const std::string rebuilt="(W) mov (1|M0) r10.0<1>:ud r11.0<0;1,0>:ud\n";
  test_require(run(check_stride,loop(rebuilt+advance(4096)+kLoad)).empty(),"a flag bit in a new address");
  const auto shifted=[](const std::string& by) {
    return "(W) shl (1|M0) r11.0<1>:ud r12.0<0;1,0>:ud "+by+":w\n(W) add (1|M0) r10.0<1>:ud r9.0<0;1,0>:ud r11.0<0;1,0>:ud\n";
  };
  const std::string round="(W) add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 1:uw\n";
  const auto rows=run(check_stride,loop(shifted("12")+kLoad+round));
  test_require(rows.size()==1 && rows[0].line==2 && rows[0].level==AsmLevel::report && rows[0].message==
      "a counter shifted into a global address moves it 4096 bytes a round, a large power of two: rows that far apart share "
      "cache sets","rows by a shifted counter");
  test_require(run(check_stride,loop(shifted("6")+kLoad+round)).empty(),"a line a round");
  test_require(run(check_stride,loop(shifted("12")+kLoad)).empty(),"nothing counts");
  return 0;
}
