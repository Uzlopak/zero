#include "core/test_support.hpp"
#include "check_shared.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text, bool fused=true) {
  const auto program=test_value(parse_asm(text));
  AsmInfo info;
  info.group={16,1,1};
  info.eufusion_off=!fused;
  return test_value(check_shared(program,info));
}
const std::string kLoad="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0220D580 {$1}\n";
std::string loop(const std::string& address) { return address+"L1:\n"+kLoad+"(W&f1.0) jmpi L1\n"; }
}

int main() {
  const auto same=run(loop("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n"));
  test_require(same.size()==1 && same[0].rule=="shared" && same[0].level==AsmLevel::speed && same[0].line==3,
      "an argument as the address");
  // r0.2 holds the thread's number: the two of a pair differ.
  test_require(run(loop("(W) mov (1|M0) r10.0<1>:ud r0.2<0;1,0>:ud\n")).empty(),"the thread number in the address");
  test_require(run("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n"+kLoad).empty(),"once");
  test_require(run(loop("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n"),false).empty(),"no pairs without fusion");
  const std::string word="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0210C580 {$1}\n";
  const auto small=run("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\nL1:\n"+word+"(W&f1.0) jmpi L1\n");
  test_require(small.size()==1 && small[0].level==AsmLevel::report,"less than a cache line");
  // A gather of the same surface that nothing reads, split between the threads, loads the lines ahead.
  const std::string setup="(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n(W) mov (8|M0) r12.0<1>:ud r0.2<0;1,0>:ud\n";
  const auto with=[&](const std::string& ahead, const std::string& after="") {
    const auto found=run(setup+"L1:\n"+ahead+"(W) send.ugm (1|M0) r20 r10 null:0 a0.2 0x2280F500 {$1}\n"+after+
        "(W&f1.0) jmpi L1\n");
    test_require(found.size()==1 && found[0].rule=="shared","one finding with a gather ahead");
    return found[0].level;
  };
  const std::string gather="(W) send.ugm (8|M0) r30 r12 null:0 a0.2 0x22100500 {$2}\n";
  test_require(with("")==AsmLevel::speed,"nothing ahead");
  test_require(with(gather)==AsmLevel::report,"the lines loaded ahead");
  test_require(with(gather,"add (8|M0) r40.0<1>:ud r30.0<1;1,0>:ud 1:uw\n")==AsmLevel::speed,"a gather that is read");
  test_require(with("(W) send.ugm (8|M0) r30 r12 null:0 a0.0 0x22100500 {$2}\n")==AsmLevel::speed,"another surface");
  // A gather the pair shares is a finding of its own, and loads nothing ahead for the other load.
  const auto both=run(setup+"L1:\n(W) send.ugm (8|M0) r30 r10 null:0 a0.2 0x22100500 {$2}\n"
      "(W) send.ugm (1|M0) r20 r10 null:0 a0.2 0x2280F500 {$1}\n(W&f1.0) jmpi L1\n");
  test_require(both.size()==2 && both[1].level==AsmLevel::speed,"a gather the pair shares");
  // dpasw shares only the last operand of a dpas: it is named where one takes the loaded data there.
  const auto names_dpasw=[&](const std::string& after) {
    const auto found=run("(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\nL1:\n"+kLoad+after+"(W&f1.0) jmpi L1\n");
    test_require(found.size()==1 && found[0].rule=="shared","one finding before the matrix instruction");
    return found[0].message.find("dpasw")!=std::string::npos;
  };
  test_require(!names_dpasw(""),"no matrix instruction");
  test_require(names_dpasw("dpas.8x8 (8|M0) r40:f r48:f r56:hf r20.0:hf\n"),"the loaded data as the shared operand");
  test_require(names_dpasw("(W) mov (8|M0) r30.0<1>:hf r20.0<1;1,0>:f\ndpas.8x8 (8|M0) r40:f r48:f r56:hf r30.0:hf\n"),
      "converted on the way");
  test_require(!names_dpasw("dpas.8x8 (8|M0) r40:f r48:f r20:hf r56.0:hf\n"),"the loaded data as weights");
  // The load fills r20 and r21: with only r20 written again, the dpas still reads what it brought.
  test_require(!names_dpasw("(W) mov (16|M0) r20.0<1>:ud r2.0<0;1,0>:ud\ndpas.8x8 (8|M0) r40:f r48:f r56:hf r20.0:hf\n"),
      "overwritten before the matrix instruction");
  test_require(names_dpasw("(W) mov (8|M0) r20.0<1>:ud r2.0<0;1,0>:ud\ndpas.8x8 (8|M0) r40:f r48:f r56:hf r20.0:hf\n"),
      "half overwritten");
  return 0;
}
