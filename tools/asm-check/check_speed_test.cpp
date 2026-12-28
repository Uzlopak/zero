#include "core/test_support.hpp"
#include "check_speed.hpp"
#include <string>
using namespace zero;

namespace {
std::string adds(int count, std::string_view wait) {
  std::string out;
  for (int i=0;i<count;++i) out+="add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f "+std::string(wait)+"\n";
  return out;
}
}

int main() {
  const auto plain=test_value(parse_asm(adds(3,"")));
  test_require(test_value(check_fusion(plain,AsmInfo{})).empty(),"fusion on");
  AsmInfo off;
  off.eufusion_off=true;
  const auto fusion=test_value(check_fusion(plain,off));
  test_require(fusion.size()==1 && fusion[0].rule=="fusion" && fusion[0].level==AsmLevel::speed && fusion[0].line==1,"fusion off");

  const auto serial=[](const std::string& text) {
    const auto program=test_value(parse_asm(text));
    return test_value(check_serial(program,AsmInfo{}));
  };
  const auto most=serial(adds(80,"{I@1}")+adds(120,"{A@1}"));
  test_require(most.size()==1 && most[0].rule=="serial" && most[0].level==AsmLevel::speed && most[0].line==81 &&
      most[0].message=="120 of 200 instructions wait for all earlier work ({A@1})","most instructions wait for all");
  test_require(serial(adds(81,"")+adds(119,"{A@1}")).empty(),"below three in five");
  test_require(serial(adds(199,"{A@1}")).empty(),"a short kernel");
  // Messages and waits are not arithmetic.
  std::string sends;
  for (int i=0;i<200;++i) sends+="sync.nop null {A@1}\n";
  test_require(serial(sends+adds(5,"{A@1}")).empty(),"syncs do not count");
  return 0;
}
