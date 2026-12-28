#include "core/test_support.hpp"
#include "check_chain.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_chain(program,AsmInfo{}));
}
// Two sums, in r112 and r120, two products each.
const std::string kA="dpas.8x1 (8|M0) r112:f null:f r8:hf r64.0:hf {$10}\n";
const std::string kB="dpas.8x1 (8|M0) r112:f r112:f r8:hf r66.0:hf {$10}\n";
const std::string kC="dpas.8x1 (8|M0) r120:f null:f r8:hf r68.0:hf {$11}\n";
const std::string kD="dpas.8x1 (8|M0) r120:f r120:f r8:hf r70.0:hf {$11}\n";
}

int main() {
  const auto both=run(kA+kB+kC+kD);
  test_require(both.size()==1 && both[0].rule=="chain" && both[0].level==AsmLevel::report && both[0].line==2 &&
      both[0].message=="dpas waiting for the dpas before it: 2, although their run holds another chain: put its dpas "
      "between them, without splitting a sum; the first here","one chain after the other");
  test_require(run(kA+kC+kB+kD).empty(),"already alternating");
  test_require(run(kA+kB).empty(),"one chain has nothing to put between");
  test_require(run(kA+kB+"L1:\n"+kC+kD).empty(),"two runs");
  // A sum carried in from before the run is a chain of its own too.
  test_require(run(kB+kB+kC).size()==1,"a sum carried in");
  // Other work between two products of a chain does not make the second one wait less.
  const std::string mov="(W) mov (8|M0) r50.0<1>:ud 0x0:ud\n";
  const auto near=run(kA+mov+kB+kC+kD);
  test_require(near.size()==1 && near[0].line==3,"a mov between");
  test_require(run(kA+mov+mov+mov+kB+kC+kD).size()==1,"the second chain still waits");
  test_require(run(kA+"(W) sync.nop null {$10.dst}\n"+kB+kC+kD).size()==1,"only the pair behind the wait");
  test_require(run(kA+mov+kC+kB+kD).empty(),"alternating, with other work");
  return 0;
}
