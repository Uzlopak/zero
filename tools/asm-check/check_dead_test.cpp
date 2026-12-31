#include "core/test_support.hpp"
#include "check_dead.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_dead(program,AsmInfo{}));
}
std::vector<size_t> lines(const std::string& text) {
  std::vector<size_t> out;
  for (const Finding& finding:scan(text)) out.push_back(finding.line);
  return out;
}
using Lines=std::vector<size_t>;
// A store that reads the two registers from `reg` on, then the end of the thread.
std::string store(const std::string& reg) {
  return "send.ugm (1|M0) null r5 "+reg+":2 0x0 0x0200E584 {A@1,$1}\n";
}
const std::string kEnd="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}\n";
const std::string kLoad="send.ugm (1|M0) r20 r5 null:0 0x0 0x0240E580 {$2}\n";
}

int main() {
  const std::string sum="add (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud 1:uw\n";
  const auto unread=scan(sum+kEnd);
  test_require(unread.size()==1 && unread[0].rule=="dead" && unread[0].level==AsmLevel::report && unread[0].line==1 &&
      unread[0].message=="nothing reads this result: drop this line","a sum nobody reads");
  test_require(lines(sum+store("r10")+kEnd).empty(),"a sum that is stored");

  const auto chain=scan(sum+"mul (8|M0) r11.0<1>:d r10.0<1;1,0>:d 3:w\n"+kEnd);
  test_require(chain.size()==2 && chain[0].message=="only lines that nothing needs read this: drop this line" &&
      chain[1].message=="nothing reads this result: drop this line","a chain that ends nowhere");

  test_require(lines(sum+"mov (8|M0) r10.0<1>:ud r30.0<1;1,0>:ud\n"+store("r10")+kEnd)==Lines{1},"written over first");
  test_require(lines(sum+"(f0.0) mov (8|M0) r10.0<1>:ud r30.0<1;1,0>:ud\n"+store("r10")+kEnd).empty(),
      "a predicated line leaves some lanes");
  test_require(lines(sum+"add (1|M0) r30.0<1>:ud r10.7<0;1,0>:ud 1:uw\n"+store("r30")+kEnd).empty(),"one lane is read");

  // A line over the lanes that are on leaves the others what stood there, and a `(W)` line reads all of them.
  const std::string clear="(W) mov (8|M0) r10.0<1>:ud 0x0:ud\nmov (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud\n";
  test_require(lines(clear+"(W) add (8|M0) r30.0<1>:ud r10.0<1;1,0>:ud 1:uw\n"+store("r30")+kEnd).empty(),
      "the zero of the lanes that are off");
  test_require(lines(clear+"add (8|M0) r30.0<1>:ud r10.0<1;1,0>:ud 1:uw\n"+store("r30")+kEnd)==Lines{1},
      "no lane that is off gets read");
  test_require(lines(clear+"add (8|M0) r30.0<1>:ud r20.0<1;1,0>:ud r10.0<0;1,0>:ud\n"+store("r30")+kEnd).empty(),
      "one lane spread over all, which may be off");
  // The clear of a0 before a masked write of it, which Intel's compiler sets everywhere.
  test_require(lines("(W) mov (8|M0) a0.0<1>:uw 0x0:uw\nadd (8|M0) a0.0<1>:uw r20.0<1;1,0>:uw 0x140:uw\n"
      "mov (8|M0) r30.0<1>:ud r[a0.0]<1,0>:ud\n"+store("r30")+kEnd).empty(),"a0 cleared first");

  // A counter that only counts, and one that ends the loop.
  const std::string loop="L1:\n(W) add (1|M0) r40.0<1>:d r40.0<0;1,0>:d 1:w\n(W) add (1|M0) r41.0<1>:d r41.0<0;1,0>:d 1:w\n"
      "(W) cmp (1|M0) (lt)f0.0 null<1>:d r41.0<0;1,0>:d 8:w\n(W&f0.0) jmpi L1\n";
  test_require(lines(loop+kEnd)==Lines{2},"a counter that only feeds itself");
  test_require(scan(loop+kEnd)[0].message=="only lines that nothing needs read this: drop this line (in a loop)",
      "where it runs again, it says so");

  const std::string compare="cmp (8|M0) (lt)f1.0 null<1>:d r20.0<1;1,0>:d 8:w\n";
  test_require(lines(compare+kEnd)==Lines{1},"a flag nobody reads");
  test_require(lines(compare+"(f1.0) mov (8|M0) r10.0<1>:ud r30.0<1;1,0>:ud\n"+store("r10")+kEnd).empty(),
      "a flag that guards a line");

  test_require(lines("(W) cmp (16|M0) (ne)f1.0 null<1>:d r20.0<1;1,0>:d 8:w\n(W) cmp (16|M16) (ne)f1.0 null<1>:d r22.0<1;1,0>:d 8:w\n"
      "(W&f1.0) mov (16|M0) r10.0<1>:ud r30.0<1;1,0>:ud\n(W&f1.0) mov (16|M16) r12.0<1>:ud r32.0<1;1,0>:ud\n"+
      store("r10")+store("r12")+kEnd).empty(),"the two halves of a flag");

  test_require(lines("mov (1|M0) f0.0<1>:uw 0xFF:uw\ncmp (2|M0) (eq)f0.0 null<1>:d r20.0<1;1,0>:d 8:w\n"
      "(f0.0) mov (8|M0) r10.0<1>:ud r30.0<1;1,0>:ud\n"+store("r10")+kEnd).empty(),"a compare of two lanes leaves six bits");

  // An accumulator keeps its line, whatever becomes of the register.
  test_require(lines("addc (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud r21.0<1;1,0>:ud {AccWrEn}\n"
      "mov (8|M0) r11.0<1>:ud acc0.0<1;1,0>:ud\n"+store("r11")+kEnd).empty(),"the carry is read");

  test_require(lines(sum+"(W) mov (1|M0) a0.0<1>:uw 0x140:uw\nmov (8|M0) r30.0<1>:ud r[a0.0]<1;1,0>:ud\n"+store("r30")+kEnd)
      .empty(),"read through a0, which points at r10");
  test_require(lines("(W) mov (1|M0) a0.0<1>:uw 0x140:uw\nmov (8|M0) r[a0.0]<1>:ud r30.0<1;1,0>:ud\n"+kEnd).empty(),
      "a write through a0 goes anywhere");

  const auto loaded=scan(kLoad+kEnd);
  test_require(loaded.size()==1 && loaded[0].message=="nothing reads what this loads","a load nobody reads");
  test_require(lines(kLoad+store("r20")+kEnd).empty(),"a load that is stored");
  test_require(lines(sum+"send.ugm (1|M0) r50 r10 null:0 0x0 0x0240E580 {$2}\n"+kEnd)==Lines{2},
      "a load may be there to fill the cache, so its address counts");
  test_require(lines(sum+"send.ugm (1|M0) r50 r10 null:0 0x0 0x0240E580 {$2}\n"+store("r50")+kEnd).empty(),
      "the address of a load");

  test_require(lines(sum+"send.ugm (1|M0) r10 r5 null:0 0x0 0x02108500 {$2}\n"+store("r10")+kEnd).empty(),
      "a block of one dword leaves the rest of its register");

  // Lanes that wait behind a goto still read what the others write over.
  const std::string split="mov (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud\n(f0.0) goto (8|M0) L1 L1\n"
      "mov (8|M0) r10.0<1>:ud r30.0<1;1,0>:ud\n"+store("r10")+"L1:\njoin (8|M0) L2\n"+store("r10")+"L2:\n";
  test_require(lines(split+kEnd).empty(),"a lane that skipped");
  return 0;
}
