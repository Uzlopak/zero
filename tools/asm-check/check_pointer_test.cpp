#include "core/test_support.hpp"
#include "check_pointer.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(std::string_view text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_pointer(program,AsmInfo{}));
}
void one(std::string_view text, size_t line, size_t earlier, std::string_view what) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].other==earlier && hits[0].rule=="pointer" &&
      hits[0].level==AsmLevel::error,what);
}
// attn_full_prefill_nvfp4: a float write through a0.4, then the integer unit moves a0.4.
const std::string write="        add (1|M0) r[a0.4]:f r20.0<0;1,0>:f r21.0<0;1,0>:f\n";
const std::string move="        add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 4:uw";
const std::string read="        mov (8|M0) r30.0<1>:f r[a0.0]<1;1,0>:f\n";
const std::string next="        add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 32:uw";
}

int main() {
  one(write+move,2,1,"the lost score");
  one(read+next,2,1,"a read through the pointer");
  test_require(scan(write+move+" {F@1}").empty() && scan(write+move+" {A@1}").empty(),"the wait");
  test_require(scan(write+"        sync.nop null {A@1}\n"+move).empty(),"a wait before");
  test_require(scan(write+"        sync.nop null {F@1}\n"+move).empty(),"a float wait before");
  one(write+"        sync.nop null {I@1}\n"+move,3,1,"a wait for the other unit");
  one(write+move+" {I@1}",2,1,"the own unit's wait");
  // F@2 waits for the float before the last one, so the last is still open.
  one(read+write+move+" {F@2}",3,2,"too large a distance");
  test_require(scan(write+read+move+" {F@2}").empty(),"the exact distance");
  test_require(scan(write+next).empty(),"another subregister");
  one(write+"        add (1|M0) a0.2<1>:ud a0.2<0;1,0>:ud 4:uw",2,1,"a dword covers two words: a0.4 and a0.5");
  one(write+"        add (8|M0) a0.0<1>:uw a0.0<1;1,0>:uw 4:uw",2,1,"eight lanes");
  one(write+"Lround:\n(W&f0.0) jmpi Lround\n"+move,4,1,"across labels and jumps");
  test_require(scan("        add (1|M0) r[a0.4]:ud r20.0<0;1,0>:ud r21.0<0;1,0>:ud\n"+move).empty(),"the integer unit keeps its order");
  test_require(scan(write+"        mov (8|M0) r30.0<1>:ud r[a0.4]<1;1,0>:ud").empty(),"reading is no move");
  return 0;
}
