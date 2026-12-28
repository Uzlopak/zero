#include "core/test_support.hpp"
#include "check_widen.hpp"
#include <string>
using namespace zero;

namespace {
// In a loop, where an instruction saved counts.
std::vector<Finding> run(const std::string& text) {
  const std::string looped="L1:\n"+text+"(W&f0.0) jmpi L1\n";   // the program views this text
  const auto program=test_value(parse_asm(looped));
  return test_value(check_widen(program,AsmInfo{}));
}
std::string add(int sub, const std::string& second="r30."+std::string("0")+"<0;1,0>:ud") {
  return "(W) add (1|M0) r20."+std::to_string(sub)+"<1>:ud r10."+std::to_string(sub)+"<0;1,0>:ud "+second+"\n";
}
}

int main() {
  const auto four=run(add(0)+add(1)+add(2)+add(3));
  test_require(four.size()==1 && four[0].rule=="widen" && four[0].level==AsmLevel::speed && four[0].line==2 &&
      four[0].message=="4 instructions of 1 lane on neighbouring elements: one of 4 lanes does them","four scalars");
  test_require(run(add(0)+add(1)).empty(),"two gain too little");
  test_require(run(add(0)+add(2)+add(4)+add(6)).empty(),"every other element");
  const std::string other="r30.1<0;1,0>:ud";
  test_require(run(add(0)+add(1,other)+add(2)+add(3)).empty(),"a source that neither stays nor steps");
  const std::string chain="(W) add (1|M0) r20.1<1>:ud r20.0<0;1,0>:ud r30.0<0;1,0>:ud\n";
  test_require(run(add(0)+chain+add(2)+add(3)).empty(),"the second reads the first");
  const std::string half="(W) mov (4|M0) r20.0<1>:ud r10.0<1;1,0>:ud\n(W) mov (4|M0) r20.4<1>:ud r10.4<1;1,0>:ud\n";
  test_require(run(half).size()==1,"two halves of a register");
  const std::string high="(W) add (4|M0) r20.0<1>:ud r10.0<1;1,0>:ud r30.0<0;1,0>:ud\n"
      "(W) add (2|M0) r20.4<1>:ud r10.4<1;1,0>:ud r30.0<0;1,0>:ud\n";
  const auto odd=run(high+"(W) add (1|M0) r20.6<1>:ud r10.6<0;1,0>:ud r30.0<0;1,0>:ud\n");
  test_require(odd.size()==1 && odd[0].line==2 && odd[0].message==
      "a chain of 4+2+1 lanes on neighbouring elements: padded to a full width, one of 8 lanes does them","a chain");
  const std::string wide="(W) mov (8|M0) r20.0<1>:ud r10.0<1;1,0>:ud\n";
  test_require(run(wide+"(W) mov (4|M0) r21.0<1>:ud r11.0<1;1,0>:ud\n").size()==1,"a chain from 8 lanes");
  test_require(run(wide+"(W) mov (8|M0) r21.0<1>:ud r11.0<1;1,0>:ud\n").empty(),"two halves of 16 lanes");
  test_require(run(high.substr(0,high.find('\n')+1)+"(W) add (2|M0) r20.6<1>:ud r10.6<1;1,0>:ud r30.0<0;1,0>:ud\n").empty(),
      "a chain with a gap");
  // 16-bit data fills half a register at 8 lanes: 16 lanes take the whole one.
  const auto halves=[](const std::string& start, const std::string& to, const std::string& from) {
    return start+" r20.0<1>:"+to+" r10.0<1;1,0>:"+from+"\n"+start+" r20.8<1>:"+to+" r10.8<1;1,0>:"+from+"\n";
  };
  const auto narrow=run(halves("(W) mov (8|M0)","hf","hf"));
  test_require(narrow.size()==1 && narrow[0].message==
      "2 instructions of 8 lanes on neighbouring elements: one of 16 lanes does them","two halves of 16-bit data");
  test_require(run(halves("mov (8|M0)","hf","hf")).empty(),"16 lanes of a SIMD8 kernel need (W)");
  test_require(run("(W) mov (8|M0) r20.8<1>:hf r10.8<1;1,0>:hf\n(W) mov (8|M0) r21.0<1>:hf r11.0<1;1,0>:hf\n").empty(),
      "halves that start in the middle of a register");
  test_require(run(halves("(W) mov (8|M0)","hf","f")).empty(),"a conversion from 32 bits is wrong at 16 lanes");
  test_require(run(halves("(W) mov (8|M0)","f","hf")).empty(),"16 results of 32 bits take two registers");

  test_require(run(halves("(W) mov (8|M0)","hf","uw")).empty(),"words are no FP16 values to move");
  test_require(run(halves("(W) mov (8|M0)","uw","hf")).empty(),"nor FP16 values words");
  test_require(run(halves("(W) mov (8|M0)","uw","w")).size()==1,"words of either sign");

  const std::string setup=add(0)+add(1)+add(2)+add(3);
  const auto once=test_value(check_widen(test_value(parse_asm(setup)),AsmInfo{}));
  test_require(once.size()==1 && once[0].level==AsmLevel::report,"setup code runs once");
  return 0;
}
