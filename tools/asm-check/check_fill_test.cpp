#include "core/test_support.hpp"
#include "check_fill.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  AsmInfo info;
  info.group={64,1,1};                                  // 8 threads
  info.local_ids=true;
  return test_value(check_fill(program,info));
}
const std::string kThread="(W) and (1|M0) r2.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud\n";
std::string test(const std::string& condition, const std::string& value="r2.0") {
  return "(W) cmp (1|M0) "+condition+"f0.0 null<1>:ud "+value+"<0;1,0>:ud 0x0:ud\n";
}
const std::string kStore="(W) send.slm (1|M0) null r10 r11:1 0x0 0x02000504\n";
const std::string kFill="L1:\n"+kStore+"(W&f1.0) jmpi L1\n";
const std::string kSkip="(W&f0.0) jmpi SKIP\n", kEnd="SKIP:\n(W) sync.bar null\n";
}

int main() {
  const auto one=run(kThread+test("(ne)")+kSkip+kFill+kEnd);
  test_require(one.size()==1 && one[0].rule=="fill" && one[0].level==AsmLevel::report,"thread 0 alone fills");
  test_require(run(kThread+kFill+kEnd).empty(),"every thread fills");
  test_require(run(kThread+test("(eq)")+kSkip+kFill+kEnd).empty(),"all but thread 0 fill");
  test_require(run(kThread+"(W) and (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud 0x1:ud\n"+test("(ne)","r3.0")+kSkip+kFill+kEnd).empty(),
      "half of the threads fill");
  test_require(run(kThread+test("(ne)","r6.0")+kSkip+kFill+kEnd).empty(),"a jump on an argument");
  test_require(run(kThread+test("(eq)")+"L1:\n(W&f0.0) send.slm (1|M0) null r10 r11:1 0x0 0x02000504\n(W&f1.0) jmpi L1\n").size()==1,
      "a predicate instead of a jump");
  test_require(run(kThread+test("(ne)")+kSkip+kStore+kEnd).empty(),"one store is no fill");
  // A thread test whose flag a later jump no longer belongs to, and one a lane.
  test_require(run(kThread+test("(ne)")+"(W&f1.0) jmpi L2\nL2:\n"+kSkip+kFill+kEnd).empty(),"a compare before another jump");
  test_require(run(kThread+"cmp (8|M0) (ne)f0.0 null<1>:ud r2.0<0;1,0>:ud 0x0:ud\n"+kSkip+kFill+kEnd).empty(),
      "a compare a lane");
  // Lane 0's local id along x, and the thread number worked out from it.
  test_require(run("(W) cmp (1|M0) (ne)f0.0 null<1>:uw r1.0<0;1,0>:uw 0x0:uw\n"+kSkip+kFill+kEnd).size()==1,"local id 0");
  test_require(run("(W) shr (1|M0) r8.5<1>:ud r1.0<0;1,0>:uw 3:w\n(W) mov (1|M0) r2.0<1>:ud r8.5<0;1,0>:ud\n"+test("(ne)")+
      kSkip+kFill+kEnd).size()==1,"a copy of the local id over 8");
  // What is loaded may differ between threads without being their number.
  test_require(run("(W) send.slm (1|M0) r2 r9 null:0 0x0 0x02108500 {$1}\n"+test("(ne)")+kSkip+kFill+kEnd).empty(),
      "a flag read from memory");
  test_require(run("(W) send.ugm (1|M0) r2 r9 r8:1 0x0 0x0410058C {$1}\n"+test("(ne)")+kSkip+kFill+kEnd).empty(),
      "an atomic's result");
  return 0;
}
