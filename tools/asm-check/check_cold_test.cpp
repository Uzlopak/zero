#include "core/test_support.hpp"
#include "check_cold.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> found(const std::string& text) {
  return test_value(check_cold(test_value(parse_asm(text)),AsmInfo{}));
}
std::string body(int count) {
  std::string text;
  for (int i=0;i<count;++i) text+="add (8|M0) r50.0<1>:f r51.0<1;1,0>:f r52.0<1;1,0>:f\n";
  return text;
}
}

int main() {
  const std::string around="L1:\n(W&f0.0) jmpi L2\n";
  const auto cold=found(around+body(64)+"L2:\n(W&f0.1) jmpi L1\n");
  test_require(cold.size()==1 && cold[0].rule=="cold" && cold[0].level==AsmLevel::report && cold[0].line==2,"a long piece");
  const auto two=found(around+body(64)+"L2:\n(W&f0.0) jmpi L3\n"+body(80)+"L3:\n(W&f0.1) jmpi L1\n");
  test_require(two.size()==1 && two[0].message.starts_with("2 jumps"),"one finding a kernel");
  test_require(found(around+body(20)+"L2:\n(W&f0.1) jmpi L1\n").empty(),"a short one");
  test_require(found("(W&f0.0) jmpi L2\n"+body(64)+"L2:\n(W) nop\n").empty(),"not in a loop");
  test_require(found("L1:\njmpi L2\n"+body(64)+"L2:\n(W&f0.1) jmpi L1\n").empty(),"always jumped");
  // An unrolled loop's exits to one label: what the earlier ones skip is the later steps, the loop's own work.
  const std::string exit="(W&f0.0) jmpi L2\n";
  test_require(found("L1:\n"+exit+body(40)+exit+body(40)+exit+body(20)+"L2:\n(W&f0.1) jmpi L1\n").empty(),"early exits");
  const auto last=found("L1:\n"+exit+body(20)+exit+body(64)+"L2:\n(W&f0.1) jmpi L1\n");
  test_require(last.size()==1 && last[0].line==23 && last[0].message.starts_with("1 jumps"),"the last exit skips a long piece");
  return 0;
}
