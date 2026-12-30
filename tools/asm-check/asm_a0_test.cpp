#include "core/test_support.hpp"
#include "asm_a0.hpp"
#include <string>
using namespace zero;

namespace {
constexpr uint32_t kEnd=128*32-1;
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
std::vector<AsmA0Reach> scan(const std::string& text) {
  const std::string whole=text+end;   // the parsed program points into it
  const auto program=test_value(parse_asm(whole));
  return test_value(asm_a0_reaches(program,128));
}
void reaches(const std::string& text, uint32_t first, uint32_t last, const char* what) {
  const auto found=scan(text);
  test_require(found.size()==1,what);
  test_require(found[0].first==first && found[0].last==last,
      (std::string(what)+": "+std::to_string(found[0].first)+"-"+std::to_string(found[0].last)).c_str());
}
const std::string load8="(W) mov (8|M0) r10.0<1>:ud r[a0.4]<1;1,0>:ud\n";
const std::string at512="(W) mov (1|M0) a0.4<1>:uw 512:uw\n";
}

int main() {
  reaches(at512+load8,512,543,"an immediate");
  reaches(at512+"(W) mov (8|M0) r10.0<1>:ud r[a0.4,64]<1;1,0>:ud\n",576,607,"an offset");
  reaches(at512+"(W) mov (8|M0) r10.0<1>:ud r[a0.4,-32]<1;1,0>:ud\n",480,511,"an offset below");
  reaches(at512+"(W) mov (1|M0) r10.0<1>:ud r[a0.4]<0;1,0>:ud\n",512,515,"one element");
  const auto written=scan(at512+"(W) mov (8|M0) r[a0.4]<1>:ud r10.0<1;1,0>:ud\n");
  test_require(written.size()==1 && written[0].write && written[0].first==512 && written[0].last==543,"a destination");
  test_require(!scan(at512+load8)[0].write,"a source");

  // An address a lane: each lane reads its own element.
  reaches("(W) mov (8|M0) a0.0<1>:uw 0x76543210:uv\n(W) shl (8|M0) a0.0<1>:uw a0.0<1;1,0>:uw 5:uw\n"
          "(W) add (8|M0) a0.0<1>:uw a0.0<1;1,0>:uw 1024:uw\n(W) mov (8|M0) r10.0<1>:ud r[a0.0]<1,0>:ud\n",
      1024,1024+15*32+3,"an address a lane");

  // A loop steps the address: from where it starts to the end of the file, or to its front.
  const std::string back="(W) cmp (8|M0) (lt)f0.0 null:d r20.0<1;1,0>:d r21.0<1;1,0>:d\n(W&f0.0) jmpi LTop\n";
  reaches(at512+"LTop:\n"+load8+"(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 32:uw\n"+back,512,kEnd,"a loop going up");
  reaches(at512+"LTop:\n"+load8+"(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw -32:w\n"+back,0,543,"a loop going down");

  // A register nothing bounds.
  reaches("(W) mov (1|M0) a0.4<1>:uw r5.0<0;1,0>:uw\n"+load8,0,kEnd,"an unknown register");
  reaches("(W) add (1|M0) a0.4<1>:uw r5.0<0;1,0>:uw 1024:uw\n"+load8,0,kEnd,"an unknown sum");
  // A mask bounds it.
  reaches("(W) and (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 0xf:ud\n(W) shl (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 5:uw\n"
          "(W) add (1|M0) a0.4<1>:uw r6.0<0;1,0>:uw 1024:uw\n"+load8,1024,1024+15*32+31,"a masked index");
  // A counter that a loop steps keeps where it started.
  reaches("(W) mov (1|M0) r6.0<1>:d 0:d\nLTop:\n(W) shl (1|M0) r7.0<1>:d r6.0<0;1,0>:d 5:w\n"
          "(W) add (1|M0) r7.0<1>:d r7.0<0;1,0>:d 3200:w\n(W) mov (1|M0) a0.2<1>:ud r7.0<0;1,0>:ud\n"+load8+
          "(W) add (1|M0) r6.0<1>:d r6.0<0;1,0>:d 1:w\n"+back,3200,kEnd,"a loop counter");
  // Two addresses packed in one dword.
  const std::string packed="(W) mov (1|M0) r6.0<1>:ud 0x04000200:ud\n(W) mov (1|M0) a0.0<1>:ud r6.0<0;1,0>:ud\n";
  const auto both=scan(packed+"(W) mov (8|M0) r10.0<1>:ud r[a0.0]<1;1,0>:ud\n(W) mov (8|M0) r11.0<1>:ud r[a0.1]<1;1,0>:ud\n");
  test_require(both.size()==2 && both[0].first==512 && both[1].first==1024 && both[1].last==1055,"a packed pair");

  // Two ways there, and a predicated write, give both values.
  reaches("(W) mov (1|M0) a0.4<1>:uw 512:uw\n(W&f0.0) jmpi LOn\n(W) mov (1|M0) a0.4<1>:uw 1024:uw\nLOn:\n"+load8,
      512,1055,"two ways");
  reaches(at512+"(W&f0.0) mov (1|M0) a0.4<1>:uw 1024:uw\n"+load8,512,1055,"a predicated write");
  // An operation that is not followed, and a write through a0 over what builds an address.
  reaches("(W) mov (1|M0) r6.0<1>:ud 512:ud\n(W) xor (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud r5.0<0;1,0>:ud\n"
          "(W) mov (1|M0) a0.4<1>:uw r6.0<0;1,0>:uw\n"+load8,0,kEnd,"another operation");
  // Whatever else writes the register that builds the address, math, a matrix product and a load among them.
  const auto after=[&](const std::string& writer, const char* what) {
    reaches("(W) mov (1|M0) r6.0<1>:ud 512:ud\n"+writer+"(W) mov (1|M0) a0.4<1>:uw r6.0<0;1,0>:uw\n"+load8,0,kEnd,what);
  };
  after("math.inv (8|M0) r6.0<1>:f r5.0<1;1,0>:f {$1}\nsync.nop null {$1.dst}\n","math");
  after("(W) send.ugm (1|M0) r6 r5 null:0 a0.2 0x22201500 {$2}\nsync.nop null {$2.dst}\n","a load");
  after("(W) mach (1|M0) r6.0<1>:d r5.0<0;1,0>:d r7.0<0;1,0>:d\n","mach");
  after("(W) addc (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud r7.0<0;1,0>:ud\n","addc");
  // A negative word is no small dword.
  reaches("(W) mov (1|M0) r6.0<1>:w -32:w\n(W) mov (1|M0) r6.1<1>:w 0:w\n(W) mov (1|M0) r7.0<1>:d r6.0<0;1,0>:d\n"
          "(W) asr (1|M0) r7.0<1>:d r7.0<0;1,0>:d 4:w\n(W) add (1|M0) r7.0<1>:d r7.0<0;1,0>:d 1024:w\n"
          "(W) mov (1|M0) a0.4<1>:uw r7.0<0;1,0>:uw\n"+load8,
      0,kEnd,"a signed word as a dword");
  const auto over=scan("(W) mov (1|M0) r6.0<1>:ud 512:ud\n(W) mov (1|M0) a0.5<1>:uw 192:uw\n"
      "(W) mov (1|M0) r[a0.5]<1>:ud r5.0<0;1,0>:ud\n(W) mov (1|M0) a0.4<1>:uw r6.0<0;1,0>:uw\n"+load8);
  test_require(over.size()==2 && over[1].first==0 && over[1].last==kEnd,"written over through a0");
  test_require(scan("(W) mov (8|M0) r10.0<1>:ud r11.0<1;1,0>:ud\n").empty(),"no indirect operand");
}
