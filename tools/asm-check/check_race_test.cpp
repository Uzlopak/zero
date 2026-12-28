#include "core/test_support.hpp"
#include "check_race.hpp"
#include <string>
using namespace zero;

namespace {
AsmInfo grouped() {
  AsmInfo info;
  info.group={64,1,1};
  info.local_ids=true;
  return info;
}
std::vector<Finding> found(const std::string& text) {
  return test_value(check_race(test_value(parse_asm(text)),grouped()));
}
// Thread t's own 64 bytes at r4.
const std::string kOwn="(W) and (1|M0) r2.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud\n(W) shl (1|M0) r4.0<1>:ud r2.0<0;1,0>:ud 6:uw\n"
    "(W) add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 64:uw\n(W) mov (1|M0) r6.0<1>:ud 0x0:ud\n";
std::string store(const std::string& at) { return "(W) send.slm (1|M0) null "+at+" r10:2 0x0 0x0200E504\n"; }
std::string load(const std::string& at) { return "(W) send.slm (1|M0) r20 "+at+" null:0 0x0 0x0220E500\n"; }
const std::string kBarrier="(W) send.gtwy (1|M0) null r9 null:0 0x0 0x02000004\n(W) sync.bar null\n";
}

int main() {
  test_require(found(kOwn+store("r4")+load("r4")).empty(),"its own block");
  const auto next=found(kOwn+store("r4")+load("r5"));
  test_require(next.size()==1 && next[0].level==AsmLevel::warning && next[0].other,"the neighbour's block");
  test_require(found(kOwn+store("r4")+kBarrier+load("r5")).empty(),"after a barrier");
  test_require(found(kOwn+load("r5")+store("r4")).size()==1,"read before the other writes");
  test_require(found(kOwn+load("r5")+kBarrier+store("r4")).empty(),"written again after the barrier");
  test_require(found(kOwn+store("r6")+load("r6")).empty(),"every thread writes what it reads");

  // Thread 0 writes, all read.
  const std::string first="(W) cmp (1|M0) (eq)f0.0 null<1>:ud r2.0<0;1,0>:ud 0x0:ud\n(W&~f0.0) jmpi SKIP\n"+store("r6")+
      "SKIP:\n";
  test_require(found(kOwn+first+load("r6")).size()==1,"one thread writes for all");
  test_require(found(kOwn+first+kBarrier+load("r6")).empty(),"and the barrier orders it");
  // Only thread 0 reads what only thread 0 wrote.
  const std::string both="(W) cmp (1|M0) (eq)f0.0 null<1>:ud r2.0<0;1,0>:ud 0x0:ud\n(W&~f0.0) jmpi SKIP\n"+store("r6")+
      load("r6")+"SKIP:\n(W) nop\n";
  test_require(found(kOwn+both).empty(),"one thread alone");
  // Behind a jump nobody can follow, who gets there is not known.
  const std::string alike="(W) cmp (1|M0) (eq)f1.0 null<1>:ud r7.0<0;1,0>:ud 0x0:ud\n(W&f1.0) jmpi SKIP\n";
  test_require(found(kOwn+alike+store("r4")+"SKIP:\n"+load("r5")).size()==1,"a jump the group takes together");
  test_require(found(kOwn+"(W&f1.0) jmpi SKIP\n"+store("r4")+"SKIP:\n"+load("r5")).empty(),"a jump nobody knows");
  // A sel names a flag for its condition and leaves it as it was.
  test_require(found(kOwn+"(W) cmp (1|M0) (eq)f1.0 null<1>:ud r7.0<0;1,0>:ud 0x0:ud\n"
      "(W) sel (1|M0) (lt)f1.0 r8.0<1>:ud r7.0<0;1,0>:ud r7.1<0;1,0>:ud\n(W&f1.0) jmpi SKIP\n"+store("r4")+"SKIP:\n"+
      load("r5")).size()==1,"a sel between the compare and the jump");
  // What a later round compares does not decide the first.
  test_require(found(kOwn+"(W) cmp (1|M0) (eq)f1.0 null<1>:ud r7.0<0;1,0>:ud 0x0:ud\nL1:\n(W&f1.0) jmpi SKIP\n"+store("r4")+
      "SKIP:\n"+load("r5")+"(W) cmp (1|M0) (eq)f1.0 null<1>:ud r20.0<0;1,0>:ud 0x0:ud\n(W&f1.1) jmpi L1\n(W) nop\n").size()==1,
      "a flag set again later in the loop");
  // A way that never set the flag cannot be the one that reads it.
  test_require(found(kOwn+"(W&f1.1) jmpi ON\n(W) cmp (1|M0) (eq)f1.0 null<1>:ud r7.0<0;1,0>:ud 0x0:ud\nON:\n(W&f1.0) jmpi SKIP\n"+
      store("r4")+"SKIP:\n"+load("r5")).size()==1,"a way around the compare");
  // A flag narrowed by a second compare of what all have alike is alike.
  const std::string narrowed="(W) cmp (1|M0) (lt)f1.0 null<1>:ud r7.0<0;1,0>:ud 0x8:ud\n"
      "(W&f1.0) cmp (1|M0) (ne)f1.0 null<1>:ud r7.1<0;1,0>:ud 0x0:ud\n(W&f1.0) jmpi SKIP\n";
  test_require(found(kOwn+narrowed+store("r4")+"SKIP:\n"+load("r5")).size()==1,"two compares of arguments");
  test_require(found(kOwn+"(W) cmp (1|M0) (lt)f1.0 null<1>:ud r2.0<0;1,0>:ud 0x8:ud\n"
      "(W&f1.0) cmp (1|M0) (ne)f1.0 null<1>:ud r7.1<0;1,0>:ud 0x0:ud\n(W&f1.0) jmpi SKIP\n"+store("r4")+"SKIP:\n"+load("r5"))
      .empty(),"narrowed from a thread number");
  // A join's label is where a thread goes once no lane is left there: lanes never pass the barrier that way.
  const std::string barrier="(W) send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {$6}\n(W) sync.bar null\n";
  test_require(found(kOwn+load("r5")+"join (8|M0) FAR\n"+barrier+"FAR:\njoin (8|M0) END\n"+store("r4")+
      "END:\n(W) nop\n").empty(),"a join's way past a barrier");
  // Lane 0 of the group: a goto on the local ids, which only thread 0 does not take.
  const std::string zero="cmp (8|M0) (eq)f0.1 null<1>:w r1.0<1;1,0>:w 0:w\n(~f0.1) goto (8|M0) SKIP SKIP\n";
  test_require(found(kOwn+zero+store("r6")+"SKIP:\n"+load("r6")).size()==1,"one lane writes for all");
  test_require(found(kOwn+zero+store("r6")+load("r6")+"SKIP:\n(W) nop\n").empty(),"and reads it alone");
  test_require(found(kOwn+store("r4")+"(f0.0) send.slm (1|M0) r20 r5 null:0 0x0 0x0220E500\n").empty(),
      "a predicate nobody knows");
  // A barrier every round.
  test_require(found(kOwn+"L1:\n"+kBarrier+load("r5")+kBarrier+store("r4")+"(W&f1.0) jmpi L1\n(W) nop\n").empty(),"rounds");
  // What the next round writes may go to another buffer.
  test_require(found(kOwn+"L1:\n"+store("r4")+kBarrier+load("r5")+"(W&f1.0) jmpi L1\n(W) nop\n").empty(),"the next round");
  return 0;
}
