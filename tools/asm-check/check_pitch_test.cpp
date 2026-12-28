#include "core/test_support.hpp"
#include "check_pitch.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_pitch(program,AsmInfo{}));
}
std::string times(int bytes, const std::string& into="r10") {
  return "(W) mul (1|M0) "+into+".0<1>:ud r5.0<0;1,0>:ud "+std::to_string(bytes)+":uw\n";
}
const std::string kLoad="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x2240E500\n";    // 128 bytes
}

int main() {
  const auto rows=run(times(1032)+kLoad);
  test_require(rows.size()==1 && rows[0].rule=="pitch" && rows[0].level==AsmLevel::report && rows[0].line==1,
      "rows of 1,032 bytes");
  test_require(run(times(1408)+kLoad).empty(),"a multiple of 64");
  test_require(run(times(1032)+"(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x2210C500\n").empty(),"less than a line in the message");
  test_require(run("(W) mul (1|M0) r10.0<1>:f r5.0<0;1,0>:f 1032.0:f\n"+kLoad).empty(),"a float is no byte count");
  test_require(run(times(1032,"r11")+"(W) add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud r11.0<0;1,0>:ud\n"+kLoad).size()==1,
      "added to a base");
  test_require(run("(W) mad (1|M0) r10.0<1>:ud r4.0<0;0>:ud r5.0<0;0>:uw 1032:uw\n"+kLoad).size()==1,"one mad");
  test_require(run(times(1032)+"(W) shl (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 6:w\n"+kLoad).empty(),"64 rows a step");
  test_require(run(times(257)+"(W) mov (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud\n"+kLoad).empty(),"written anew since");
  test_require(run(times(1032)+kLoad+kLoad).size()==1,"once a multiply");
  const std::string next="(W) add (1|M0) r11.0<1>:ud r10.0<0;1,0>:ud 8192:uw\n";
  const std::string other="(W) send.ugm (1|M0) r30 r11 null:0 0x0 0x2240E500\n";
  const auto apart=run(kLoad+next+other);
  test_require(apart.size()==1 && apart[0].line==3 && apart[0].message.find("8192 bytes apart")!=std::string::npos,
      "two rows side by side");
  test_require(run(next+other).empty(),"one row");
  test_require(run(kLoad+"(W) add (1|M0) r11.0<1>:ud r10.0<0;1,0>:ud 1024:uw\n"+other).empty(),"near rows");
  test_require(run(kLoad+next+"(W) mov (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud\n"+other).empty(),"written anew");
  test_require(run(kLoad+"(W) add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 8192:uw\n"+kLoad).empty(),"a pointer that moves on");
  return 0;
}
