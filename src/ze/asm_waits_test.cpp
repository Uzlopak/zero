#include "core/test_support.hpp"
#include "ze/asm_waits.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<MissingWait> scan(std::string_view text) { return test_value(find_missing_waits(text)); }
void one(std::string_view text, size_t line, size_t earlier, std::string_view hazard, std::string_view what) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].earlier==earlier && hits[0].hazard==hazard,what);
}
const std::string add="        add (8|M0) r10.0<1>:f r12.0<1;1,0>:f 1.0:f\n";
const std::string use="        mul (8|M0) r14.0<1>:f r10.0<1;1,0>:f r16.0<1;1,0>:f";
std::string filler(size_t count) {
  std::string s;
  for (size_t i=0;i<count;++i) s+="        add (8|M0) r"+std::to_string(40+i)+".0<1>:f r60.0<1;1,0>:f 1.0:f\n";
  return s;
}
}

int main() {
  one(add+use,2,1,"read after write","a use right after the write");
  test_require(scan(add+use+" {F@1}").empty(),"F@1 covers the last float");
  test_require(scan(add+use+" {A@1}").empty(),"A@1 covers every unit");
  test_require(scan(add+use+" {@1}").empty(),"@1 means the own unit");
  test_require(scan(add+use+" {Compacted,F@1}").empty(),"the wait beside other tags");
  one(add+use+" {I@1}",2,1,"read after write","a wait for the other unit");
  // F@n waits for the n-th last float and all before it, so a distance that is too large misses the later ones.
  one(filler(1)+add+use+" {F@2}",3,2,"read after write","too large a distance");
  test_require(scan(add+filler(1)+use+" {F@1}").empty(),"a smaller distance covers more");
  test_require(scan(add+filler(1)+use+" {F@2}").empty(),"the exact distance");
  test_require(scan(add+"        mov (8|M0) r50.0<1>:ud r51.0<1;1,0>:ud\n"+use+" {F@1}").empty(),"an integer instruction does not count for F");
  // Eleven instructions apart is reported, twelve is not.
  one(add+filler(10)+use,12,1,"read after write","eleven apart");
  test_require(scan(add+filler(11)+use).empty(),"twelve apart");
  // A wait on an earlier instruction, a sync or a message covers it as well.
  test_require(scan(add+"        sync.nop null {A@1}\n"+use).empty(),"sync.nop");
  test_require(scan(add+"(W)     send.ugm (1|M0) r70 r71 null:0 a0.0 0x2220D500 {ExBSO,A@1,$8}\n"+use).empty(),"a message that waits");
  one(add+"        sync.nop null {$8.dst}\n"+use,3,1,"read after write","a token is no register wait");
  // Between units the order of writes, and of a read and a write, needs a wait too; within one it does not.
  const std::string integer="        mov (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud\n";
  one(add+integer,2,1,"write after write","two units write");
  one(use+"\n"+integer,2,1,"write after read","a write overtakes the read");
  test_require(scan(add+add).empty(),"one unit keeps its own order");
  // An integer result of a float runs in the integer unit.
  test_require(scan("        mov (8|M0) r10.0<1>:d r20.0<1;1,0>:f\n"+use+" {I@1}").empty(),"float to integer");
  one("        mov (8|M0) r10.0<1>:f r20.0<1;1,0>:d\n"+use+" {I@1}",2,1,"read after write","integer to float is a float instruction");
  // Regions: only the bytes really used count.
  test_require(scan("(W)     mov (1|M0) r10.0<1>:ud 1:ud\n        mov (4|M0) r14.0<1>:ud r10.4<1;1,0>:ud\n").empty(),"the other half of a register");
  one("(W)     mov (1|M0) r10.7<1>:ud 1:ud\n        mov (8|M0) r14.0<1>:ud r10.0<1;1,0>:ud\n",2,1,"read after write","the last lane");
  one("(W)     mov (1|M0) r10.3<1>:uw 1:uw\n        mov (8|M0) r14.0<1>:ud r9.16<2;1,0>:uw\n        mov (8|M0) r15.0<1>:ud r10.0<2;1,0>:ub\n",3,1,
      "read after write","a stride over bytes") ;
  one("(W)     mov (1|M0) r10.1<1>:ud 1:ud\n        bfn.0xF8 (8|M0) r14.0<1>:ud r20.0<1;0>:ud r10.1<0;0>:ud r21.0<1>:ud\n",2,1,"read after write","a scalar in a three-source operand");
  one(add+"        math.exp (8|M0) r14.0<1>:f r10.0<1;1,0>:f {$0}",2,1,"read after write","math reads");
  one(add+"        cmp (8|M0) (ge)f1.0 null<1>:f r10.0<1;1,0>:f 0:f",2,1,"read after write","a compare");
  one(add+"        mul (8|M0) r14.0<1>:f -r10.0<1;1,0>:f (abs)r16.0<1;1,0>:f",2,1,"read after write","a negated operand");
  // Labels and jumps end the scan; comments do not.
  test_require(scan(add+"Lnext:\n"+use).empty(),"a label");
  test_require(scan(add+"(W&f1.0) jmpi Lnext\n"+use).empty(),"a jump");
  one(add+"// {A@1} and a jmpi in a comment\n\n"+use,4,1,"read after write","a comment");
  // Overwritten in between: only the later write matters, and it is covered.
  test_require(scan(add+add+use+" {F@1}").empty(),"the later write is covered");
  test_require(!find_missing_waits("        mov (8|M0) r10.0<1>:ud r20.0<1;x,0>:ud\n"),"a region that cannot be read is an error");
  test_require(!find_missing_waits("        mov (8|M0 r10.0<1>:ud r20.0<1;1,0>:ud\n"),"a line that cannot be read is an error");
}
