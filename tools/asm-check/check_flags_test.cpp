#include "core/test_support.hpp"
#include "check_flags.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> found(const std::string& text) {
  return test_value(check_flags(test_value(parse_asm(text)),AsmInfo{}));
}
const std::string one="(W) cmp (1|M0) (eq)f0.0 null<1>:ud r2.0<0;1,0>:ud 1:uw\n";
const std::string eight="cmp (8|M0) (eq)f0.0 null<1>:ud r2.0<1;1,0>:ud 1:uw\n";
std::string mov(const std::string& predicate, const std::string& size) {
  return "("+predicate+") mov ("+size+") r11.0<1>:ud r8.0<1;1,0>:ud\n";
}
}

int main() {
  const auto two=found(one+mov("W&f0.0","2|M0"));
  test_require(two.size()==1 && two[0].rule=="flags" && two[0].level==AsmLevel::warning && two[0].line==2 && two[0].other==1,
      "one lane written, two read");
  test_require(found(one+mov("W&f0.0","1|M0")).empty(),"one and one");
  test_require(found(eight+mov("W&~f0.0","8|M0")).empty(),"a negated predicate");
  test_require(found(eight+one+mov("f0.0","8|M0")).size()==1,"a later, narrower write");
  test_require(found(eight+"(W) cmp (1|M0) (eq)f0.1 null<1>:ud r2.0<0;1,0>:ud 1:uw\n"+mov("f0.1","8|M0")).size()==1,
      "the other half of the register has its own width");
  // A jump that goes round the write often goes round the read too, so a flag with no write on the way is left alone.
  test_require(found(mov("f1.0","8|M0")).empty(),"never written");
  test_require(found("(W&f1.1) jmpi L1\n"+eight+"L1:\n"+mov("f0.0","8|M0")).empty(),"written on one way only");
  test_require(found("cmp (16|M0) (eq)f0.0 null<1>:ud r2.0<1;1,0>:ud 1:uw\n"+mov("f0.0","8|M8")).empty(),"the upper lanes");
  test_require(found(eight+"cmp (8|M8) (eq)f0.0 null<1>:ud r3.0<1;1,0>:ud 1:uw\n"+mov("f0.0","16|M0")).empty(),"two halves");
  test_require(found("(W) mov (1|M0) f0.0<1>:uw r2.0<0;1,0>:uw\n"+mov("f0.0","16|M0")).empty(),"written as a word");
  test_require(found("(W) mov (1|M0) f1.0<1>:ud r2.0<0;1,0>:ud\n"+mov("f1.0","16|M16")).empty(),"and as a dword");
  test_require(found(eight+"(f0.0) "+one.substr(4)+mov("f0.0","8|M0")).empty(),"a predicated write keeps the other bits");
  const auto ways=found(eight+"(W&f0.0) jmpi L1\n"+one+"L1:\n"+mov("f0.0","8|M0"));
  test_require(ways.size()==1 && ways[0].line==5,"narrow on one way");
  test_require(found(eight+"L1:\n"+mov("f0.0","8|M0")+"(W&f0.0) jmpi L1\n").empty(),"round a loop");
  test_require(found(one+"sel (8|M0) (ge)f0.0 r4.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f\n"+mov("f0.0","8|M0")).size()==1,
      "a sel writes no flag");
  return 0;
}
