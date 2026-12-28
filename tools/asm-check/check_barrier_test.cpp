#include "core/test_support.hpp"
#include "check_barrier.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text, bool group=true) {
  const auto program=test_value(parse_asm(text));
  AsmInfo info;
  if (group) info.group={64,1,1};                       // 8 threads
  info.local_ids=true;
  return test_value(check_barriers(program,info));
}
const std::string kThread="(W) and (1|M0) r2.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud\n";
const std::string kBarrier="(W) sync.bar null\n", kSkip="(W&f0.0) jmpi SKIP\n";
// A label needs an instruction behind it to be jumped to.
const std::string kEnd="SKIP:\n(W) nop\n";
std::string test(const std::string& condition, const std::string& right, const std::string& left="r2.0<0;1,0>:ud") {
  return "(W) cmp (1|M0) "+condition+"f0.0 null<1>:ud "+left+" "+right+":ud\n";
}
// Whether a warning names the barrier that the jump leaves to part of the group.
bool warned(const std::vector<Finding>& found) {
  return found.size()==1 && found[0].rule=="barrier" && found[0].level==AsmLevel::warning && found[0].other;
}
const std::string kSignal="(W) send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {$6}\n";
const std::string kLoad="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x0210C580 {$1}\n";
const std::string kLocal="(W) send.slm (1|M0) r22 r11 null:0 0x0 0x0240E500 {$7}\n";
const std::string kFence="(W) send.ugm (1|M0) r2 r9 null:0 0x0 0x0210001F {$2}\n";
}

int main() {
  const auto every=run("L1:\n"+kBarrier+"(W&f0.0) jmpi L1\n");
  test_require(every.size()==1 && every[0].rule=="barrier" && every[0].level==AsmLevel::report,"a barrier a round");
  test_require(run(kBarrier).empty(),"one barrier");

  const auto one=run(kThread+test("(ne)","0x0")+kSkip+kBarrier+"SKIP:\n"+kBarrier);
  test_require(warned(one) && one[0].line==4 && one[0].other==3,"thread 0 alone meets");
  test_require(warned(run(kThread+test("(lt)","4")+kSkip+kBarrier+kEnd)),"half of the threads skip it");
  test_require(warned(run(test("(ge)","0x20","r1.0<0;1,0>:uw")+kSkip+kBarrier+kEnd)),"by lane 0's local id");
  test_require(warned(run(kThread+test("(eq)","0x3")+"(f0.0) goto (8|M0) SKIP SKIP\n"+kBarrier+kEnd)),"a goto");
  // A goto's second label is where its lanes go; the first only where the thread goes on while none are left.
  test_require(warned(run(kThread+test("(eq)","0x3")+"(f0.0) goto (8|M0) NEAR SKIP\nNEAR:\njoin (8|M0) SKIP\n"+kBarrier+kEnd)),
      "lanes that leave past the barrier");
  // A group without work ends early, thread 0 behind a store of its own: nobody there goes on to the barrier.
  const std::string early=kThread+"(W) cmp (8|M0) (lt)f1.0 null<1>:ud r7.0<0;1,0>:ud r7.1<0;1,0>:ud\n"
      "(f1.0) goto (8|M0) WORK WORK\n"+test("(eq)","0x0")+"(~f0.0) goto (8|M0) WORK SKIP\n(W) nop\n"
      "goto (8|M0) WORK SKIP\nWORK:\njoin (8|M0) SKIP\n"+kBarrier+kEnd;
  test_require(run(early).empty(),"two ways out that both end");
  // Lane 0 of thread 0 goes its own way and may leave early: its other lanes still arrive with all the threads.
  const std::string alone="(W) cmp (8|M0) (eq)f1.1 null<1>:w r1.0<1;1,0>:w 0:w\n";
  const std::string leave="(W) cmp (1|M0) (eq)f0.0 null<1>:ud r7.0<0;1,0>:ud 0x0:ud\n(f0.0) goto (8|M0) ON SKIP\n";
  test_require(run(alone+"(~f1.1) goto (8|M0) ON ON\n"+leave+"ON:\njoin (8|M0) SKIP\n"+kBarrier+kEnd).empty(),
      "seven lanes arrive for their thread");
  test_require(warned(run(alone+"(~f1.1) goto (8|M0) ON ON\n"+kBarrier+"ON:\n(W) nop\n")),"a barrier one thread's lane runs");
  test_require(run(kThread+test("(lt)","8")+kSkip+kBarrier+kEnd).empty(),"all eight threads pass");
  test_require(run(test("(lt)","0x40","r1.0<0;1,0>:uw")+kSkip+kBarrier+kEnd).empty(),"all local ids pass");
  test_require(run(kThread+test("(ne)","0x0")+kSkip+kThread+"SKIP:\n"+kBarrier).empty(),"only work is skipped");
  test_require(run(test("(lt)","4","r6.0<0;1,0>:ud")+kSkip+kBarrier+kEnd).empty(),"a jump on an argument");
  test_require(run(kThread+test("(ne)","0x0")+kSkip+kBarrier+kEnd,false).empty(),"a group the host picks");

  // Set only where an earlier flag was: it says nothing about the threads in the other modes (`sample`).
  test_require(run(kThread+"(W&f0.0) cmp (1|M0) (ge)f0.0 null<1>:ud r2.0<0;1,0>:ud 0x2:ud\n"+kSkip+kBarrier+kEnd).empty(),
      "a compare that runs only sometimes");

  const auto late=run(kSignal+kBarrier+kLoad);
  test_require(late.size()==1 && late[0].rule=="barrier" && late[0].level==AsmLevel::report && late[0].line==3 &&
      late[0].other==2,"a load behind the wait");
  test_require(run(kSignal+kLoad+kBarrier).empty(),"sent before the wait");
  test_require(run(kSignal+kBarrier+kLocal+kLoad).empty(),"after what the barrier guards");
  test_require(run(kFence+kSignal+kBarrier+kLoad).empty(),"a global fence: the load may read what others wrote");
  test_require(run(kSignal+kBarrier+"L1:\n"+kLoad).empty(),"behind a label");
  const std::string store="(W) send.ugm (1|M0) null r10 r11:1 0x0 0x0200C584\n";
  test_require(run(store+kSignal+kBarrier+kLoad).empty(),"global stores ahead: the load may read them");
  test_require(run(kSignal+kBarrier+"(W) send.ugm (1|M0) null r10 r11:1 0x0 0x0200C584\n").empty(),"a store");
  return 0;
}
