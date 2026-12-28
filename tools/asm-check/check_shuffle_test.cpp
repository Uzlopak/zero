#include "core/test_support.hpp"
#include "check_shuffle.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> found(const std::string& text) {
  return test_value(check_shuffle(test_value(parse_asm(text)),AsmInfo{}));
}
std::string moves(int count, std::string_view from="ud") {
  std::string text;
  for (int i=0;i<count;++i)
    text+="(W) mov (8|M0) r"+std::to_string(40+i)+".0<1>:ud r"+std::to_string(20+i)+".0<1;1,0>:"+std::string(from)+"\n";
  return text;
}
const std::string kDot="dpas.8x8 (8|M0) r112:f r112:f r64:hf r40.0:hf {$10}\n";
}

int main() {
  const auto copied=found(moves(8)+kDot);
  test_require(copied.size()==1 && copied[0].rule=="shuffle" && copied[0].level==AsmLevel::report && copied[0].line==1,
      "eight copies for one dpas");
  test_require(found(moves(4)+kDot).empty(),"a few");
  test_require(found(moves(8,"f")+kDot).empty(),"conversions are work of their own");
  test_require(found(moves(8)+"add (8|M0) r60.0<1>:ud r40.0<1;1,0>:ud r41.0<1;1,0>:ud\n").empty(),"no dpas");
  return 0;
}
