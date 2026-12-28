#include "core/test_support.hpp"
#include "check_carry.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(std::string_view text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_carry(program,AsmInfo{}));
}
void one(std::string_view text, size_t line, std::string_view says, std::string_view what) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].rule=="carry" && hits[0].level==AsmLevel::error &&
      hits[0].message.find(says)!=std::string::npos,what);
}
// The lost carry of six kernels until 91d62cab, and the fixed form.
const std::string lost="(W)     addc (1|M0) r6.2<1>:ud r4.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@1}\n";
const std::string sum="(W)     addc (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@1}\n";
const std::string carry="(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}\n";
std::string filler(size_t count) {
  std::string s;
  for (size_t i=0;i<count;++i) s+="        nop\n";
  return s;
}
}

int main() {
  one(lost+carry,1,"sum","the lost carry");
  test_require(scan(sum+"(W)     mov (1|M0) r6.2<1>:ud r14.0<0;1,0>:ud {I@1}\n"+carry).empty(),"the fix");
  one(sum+"(W)     mov (1|M0) r7.1<1>:ud acc0.0<0;1,0>:ud\n",2,"carry is read","a carry into element 1");
  one(sum+"(W)     add3 (1|M0) r7.3<1>:ud r5.0<0;0>:ud acc0.0<0;0>:d r1.0<0>:ud\n",2,"carry is read","an add3");
  one(sum+filler(7)+"(W)     mov (1|M0) r7.1<1>:ud acc0.0<0;1,0>:ud\n",9,"carry is read","eight instructions after");
  test_require(scan(sum+filler(8)+"(W)     mov (1|M0) r7.1<1>:ud acc0.0<0;1,0>:ud\n").empty(),"nine are too far");
  test_require(scan("(W)     mov (1|M0) r7.1<1>:ud acc0.0<0;1,0>:ud\n").empty(),"no addc before");
  test_require(scan("        addc (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud r1.0<1;1,0>:ud {AccWrEn}\n").empty(),"eight lanes");
  return 0;
}
