#include "core/test_support.hpp"
#include "check_bytes.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(std::string_view text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_bytes(program,AsmInfo{}));
}
// Eight bytes, one a lane, into r20.
const std::string load="(W) send.ugm (8|M0) r20 r30 null:0 0x0 0x02100900\n";
void one(const std::string& text, size_t line, std::string_view what) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].other==1 && hits[0].rule=="bytes" &&
      hits[0].level==AsmLevel::error,what);
}
}

int main() {
  one(load+"mov (8|M0) r40.0<1>:f r20.0<1;1,0>:ud\n",2,"the whole dword");
  one(load+"add (8|M0) r40.0<1>:d r20.0<2;1,0>:uw 1:w\n",2,"the low word");
  test_require(scan(load+"mov (8|M0) r40.0<1>:f r20.0<4;1,0>:ub\n").empty(),"the low byte");
  test_require(scan(load+"and (8|M0) r40.0<1>:ud r20.0<1;1,0>:ud 0xFF:uw\n").empty(),"the low byte by a mask");
  one(load+"and (8|M0) r40.0<1>:ud r20.0<1;1,0>:ud 0xFFFF:uw\n",2,"a mask of a word");
  test_require(scan(load+"mov (8|M0) r20.0<1>:ud r31.0<1;1,0>:ud\nmov (8|M0) r40.0<1>:f r20.0<1;1,0>:ud\n").empty(),"written anew");
  one(load+"mov (4|M0) r20.0<1>:ud r31.0<1;1,0>:ud\nmov (8|M0) r40.0<1>:f r20.0<1;1,0>:ud\n",3,"half written anew");
  // Another message into the register, and a load of dwords, leave nothing undefined.
  test_require(scan(load+"(W) send.ugm (8|M0) r20 r30 null:0 0x0 0x02100500\nmov (8|M0) r40.0<1>:f r20.0<1;1,0>:ud\n").empty(),
      "loaded again as dwords");
  test_require(scan("(W) send.ugm (8|M0) r20 r30 null:0 0x0 0x02100500\nmov (8|M0) r40.0<1>:f r20.0<1;1,0>:ud\n").empty(),"dwords");
  // A copy of whole dwords computes nothing: the copy carries the undefined bytes on.
  const std::string copied=load+"mov (8|M0) r50.0<1>:ud r20.0<1;1,0>:ud\n";
  test_require(scan(copied).empty() && scan(copied+"mov (8|M0) r40.0<1>:f r50.0<4;1,0>:ub\n").empty(),"a copy, then its low byte");
  one(copied+"mov (8|M0) r40.0<1>:f r50.0<1;1,0>:ud\n",3,"a copy, then the whole dword");
  // The jump graph carries it: a label reached only by a jump.
  one(load+"jmpi L1\nL2:\nnop\nL1:\nmov (8|M0) r40.0<1>:f r20.0<1;1,0>:ud\n",6,"behind a jump");
  return 0;
}
