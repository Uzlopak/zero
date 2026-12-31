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
// A matrix instruction that takes nothing from the load.
const std::string kDpas="dpas.8x8 (8|M0) r40:f r48:f r56:hf r60.0:hf\n";
const std::string kArgument="(W) mov (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud\n";
std::string loop(const std::string& setup, const std::string& body=kLoad+kDpas) {
  return setup+"L1:\n"+body+"(W&f1.0) jmpi L1\n";
}
}

int main() {
  const auto same=run(loop(kArgument));
  test_require(same.size()==1 && same[0].rule=="shared" && same[0].level==AsmLevel::speed && same[0].line==3,
      "an argument as the address");
  // r0.2 holds the thread's number: the two of a pair differ.
  test_require(run(loop("(W) mov (1|M0) r10.0<1>:ud r0.2<0;1,0>:ud\n")).empty(),"the thread number in the address");
  test_require(run(kArgument+kLoad+kDpas).empty(),"once");
  test_require(run(loop(kArgument),false).empty(),"no pairs without fusion");
  const std::string word="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0210C580 {$1}\n";
  const auto small=run(loop(kArgument,word+kDpas));
  test_require(small.size()==1 && small[0].level==AsmLevel::report,"less than a cache line");
  // Sharing gained only beside a matrix instruction: a vector loop measured level.
  const auto vector=run(loop(kArgument,kLoad));
  test_require(vector.size()==1 && vector[0].level==AsmLevel::report,"no matrix instruction in the loop");
  const auto outside=run(loop(kArgument,kLoad)+kDpas);
  test_require(outside.size()==1 && outside[0].level==AsmLevel::report,"a matrix instruction outside the loop");
  const auto nested=run(kArgument+"L0:\nL1:\n"+kLoad+"(W&f1.0) jmpi L1\n"+kDpas+"(W&f1.1) jmpi L0\n");
  test_require(nested.size()==1 && nested[0].level==AsmLevel::speed,"a matrix instruction in the loop around");
  // A predicate that differs between the two may give each load to one of them.
  const std::string predicated="(W&f0.0) send.ugm (1|M0) r20 r10 null:0 0x0 0x0220D580 {$1}\n";
  const auto by=[&](const std::string& value) {
    return run(loop(kArgument+"(W) and (1|M0) (eq)f0.0 null<1>:ud "+value+" 0x1:uw\n",predicated+kDpas));
  };
  const auto parity=by("r0.2<0;1,0>:ud");
  test_require(parity.size()==1 && parity[0].level==AsmLevel::report,"a predicate on the thread number");
  const auto argument=by("r2.0<0;1,0>:ud");
  test_require(argument.size()==1 && argument[0].level==AsmLevel::speed,"a predicate the two agree on");
  // A gather of the same surface that nothing reads, split between the threads, loads the lines ahead.
  const std::string setup=kArgument+"(W) mov (8|M0) r12.0<1>:ud r0.2<0;1,0>:ud\n";
  const auto with=[&](const std::string& ahead, const std::string& after="") {
    const auto found=run(loop(setup,ahead+"(W) send.ugm (1|M0) r20 r10 null:0 a0.2 0x2280F500 {$1}\n"+after+kDpas));
    test_require(found.size()==1 && found[0].rule=="shared","one finding with a gather ahead");
    return found[0].level;
  };
  const std::string gather="(W) send.ugm (8|M0) r30 r12 null:0 a0.2 0x22100500 {$2}\n";
  test_require(with("")==AsmLevel::speed,"nothing ahead");
  test_require(with(gather)==AsmLevel::report,"the lines loaded ahead");
  test_require(with(gather,"add (8|M0) r40.0<1>:ud r30.0<1;1,0>:ud 1:uw\n")==AsmLevel::speed,"a gather that is read");
  test_require(with("(W) send.ugm (8|M0) r30 r12 null:0 a0.0 0x22100500 {$2}\n")==AsmLevel::speed,"another surface");
  // A gather the pair shares is a finding of its own, and loads nothing ahead for the other load.
  const auto both=run(loop(setup,"(W) send.ugm (8|M0) r30 r10 null:0 a0.2 0x22100500 {$2}\n"
      "(W) send.ugm (1|M0) r20 r10 null:0 a0.2 0x2280F500 {$1}\n"+kDpas));
  test_require(both.size()==2 && both[1].level==AsmLevel::speed,"a gather the pair shares");
  // dpasw shares only the last operand of a dpas: it is named where one takes the loaded data there.
  const auto names_dpasw=[&](const std::string& after) {
    const auto found=run(loop(kArgument,kLoad+after));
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
