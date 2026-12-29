#include "core/test_support.hpp"
#include "check_hints.hpp"
#include <format>
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(decltype(&check_cache) rule, const std::string& text, const AsmInfo& info={}) {
  const auto program=test_value(parse_asm(text));
  return test_value(rule(program,info));
}
std::string loop(const std::string& body) { return "L1:\n"+body+"(W&f0.0) jmpi L1\n"; }
const std::string kLoad="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0210C580 {$1}\n";
const std::string kDpas="dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf {$2}\n";
}

int main() {
  const auto plain=run(check_cache,loop(kLoad+kLoad));
  test_require(plain.size()==1 && plain[0].rule=="cache" && plain[0].level==AsmLevel::report &&
      plain[0].message=="2 global messages in loops take the default cache setting","defaults");
  test_require(run(check_cache,loop("(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0216C580 {$1}\n")).empty(),"a setting");

  const auto rounded=run(check_exact_math,"math.invm (8|M0) (eo)f0.0 r20.0:f r30.0:f r40.0:f\n");
  test_require(rounded.size()==1 && rounded[0].rule=="exactmath","invm");

  const auto small=run(check_matrix,kDpas);
  test_require(small.size()==1 && small[0].rule=="matrix" && small[0].level==AsmLevel::report,"a dpas with 128 registers");
  AsmInfo large;
  large.grf=256;
  test_require(run(check_matrix,kDpas,large).empty(),"with 256");
  std::string mads;
  for (int i=0;i<32;++i) mads+="mad (8|M0) r20.0<1>:f r20.0<1;0>:f r30.0<1;0>:f r40.0<0>:f\n";
  const auto product=run(check_matrix,loop(mads));
  test_require(product.size()==1 && product[0].message.find("matrix unit")!=std::string::npos,"a product in mads");
  test_require(run(check_matrix,mads).empty(),"not in a loop");
  // y += a*x on rows loaded each round is a scaled add: nothing is summed, and dpas only sums.
  std::string scaled="(W) send.ugm (1|M0) r48 r10 null:0 0x0 0x0280C500 {$1}\n"
                     "(W) send.ugm (1|M0) r56 r11 null:0 0x0 0x0280C500 {$2}\n";
  std::string sums=scaled, kept;
  for (int i=0;i<16;++i) {
    const auto add=[&](int to) { return std::format("mad (8|M0) r{}.0<1>:f r{}.0<1;0>:f r{}.0<1;0>:f r99.0<0>:f\n",to,to,80+i); };
    scaled+=add(48+i);
    sums+=add(48+i)+add(48+i);
    kept+=add(20+i)+add(40+i);
  }
  test_require(run(check_matrix,loop(scaled+scaled)).empty(),"a scaled add onto rows loaded before each use");
  test_require(run(check_matrix,loop(sums)).size()==1,"two terms on a loaded row");
  test_require(run(check_matrix,loop(kept)).size()==1,"sums kept from round to round");
  // A dequantisation, value = q*scale - min, adds onto nothing, and a register set again starts a new sum.
  std::string unpacked, again, accumulated;
  for (int i=0;i<32;++i) {
    unpacked+="mad (8|M0) r20.0<1>:f r99.0<0;0>:f r30.0<1;0>:f r98.0<0>:f\n"
              "mad (8|M0) acc0.0<1>:f r99.0<0;0>:f r30.0<1;0>:f r98.0<0>:f\n";
    again+="mul (8|M0) r21.0<1>:f r30.0<1;1,0>:f r31.0<1;1,0>:f\n"
           "mad (8|M0) r21.0<1>:f r21.0<1;0>:f r30.0<1;0>:f r98.0<0>:f\n";
    accumulated+="mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r30.0<1;0>:f r98.0<0>:f\n";
  }
  test_require(run(check_matrix,loop(unpacked)).empty(),"dequantisations");
  test_require(run(check_matrix,loop(again)).empty(),"one term a sum");
  test_require(run(check_matrix,loop(accumulated)).size()==1,"a sum in an accumulator");
  // Compiled code gives each partial sum a new register.
  std::string renamed;
  for (int i=0;i<32;++i)
    renamed+=std::format("mad (8|M0) r{}.0<1>:f r{}.0<1;0>:f r30.0<1;0>:f r98.0<0>:f\n",101+i,100+i);
  test_require(run(check_matrix,loop(renamed)).size()==1,"a sum handed on from register to register");

  const std::string fence="(W) send.ugm (1|M0) r2 r3 null:0 0x0 0x0210001F {$1}\n";
  const auto fenced=run(check_fences,loop(fence+fence));
  test_require(fenced.size()==1 && fenced[0].rule=="fence" && fenced[0].level==AsmLevel::report &&
      fenced[0].message=="2 fences on global memory in loops: each waits for the writes before it","fences every round");
  test_require(run(check_fences,fence).empty(),"one fence");
  test_require(run(check_fences,loop("(W) send.slm (1|M0) r2 r3 null:0 0x0 0x0210001F {$1}\n")).empty(),"an SLM fence");

  const std::string rows="(W) shl (1|M0) r3.1<1>:ud r0.6<0;1,0>:ud 1:w\n";
  const auto flat=run(check_passes,rows+kDpas);
  test_require(flat.size()==1 && flat[0].rule=="passes" && flat[0].level==AsmLevel::report,"a grid of two dimensions");
  test_require(run(check_passes,rows+"(W) mul (1|M0) r3.3<1>:ud r0.7<0;1,0>:ud r2.2<0;1,0>:uw\n"+kDpas).empty(),"three");
  test_require(run(check_passes,"(W) mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud\n"+rows+
      "(W) mov (1|M0) r3.3<1>:ud r240.7<0;1,0>:ud\n"+kDpas).empty(),"read from a copy of r0");
  test_require(run(check_passes,kDpas).empty(),"one dimension");
  test_require(run(check_passes,rows).empty(),"no matrix unit");

  const auto tiny=run(check_tiny,kLoad);
  test_require(tiny.size()==1 && tiny[0].rule=="tiny" && tiny[0].level==AsmLevel::report,"a kernel of one load");
  test_require(run(check_tiny,loop(kLoad)).empty(),"a loop");
  return 0;
}
