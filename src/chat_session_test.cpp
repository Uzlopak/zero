#include "chat_session.hpp"
#include "test_support.hpp"

#include <vector>

namespace {
using namespace zero;
using Tokens=std::vector<uint32_t>;

// A drafting model can take tokens past the end of an answer; it keeps them when
// they begin the next input.
void prefix() {
  const Tokens input{1,2,3,9,4,5};
  test_require(holds_prefix({},0,input),"an empty model");
  test_require(holds_prefix(Tokens{1,2,3},3,input),"the history");
  test_require(holds_prefix(Tokens{1,2,3,9,7},4,input),"the end token past the history");
  test_require(holds_prefix(Tokens{1,2,3,9},2,input),"part of the history");
  test_require(!holds_prefix(Tokens{1,2,3,8},4,input),"another token past the history");
  test_require(!holds_prefix(Tokens{1,2,3},4,input),"more tokens than recorded");
  test_require(!holds_prefix(Tokens{1,2,3,9,4,5,6},7,input),"more tokens than the input");
}

void utf8() {
  test_require(incomplete_utf8("ab")==0,"ASCII");
  test_require(incomplete_utf8("a\xc3")==1,"a lead byte");
  test_require(incomplete_utf8("a\xc3\xa9")==0,"a whole character");
  test_require(incomplete_utf8("\xe2\x82")==2,"two of three bytes");
}
}

int main() {
  prefix();
  utf8();
}
