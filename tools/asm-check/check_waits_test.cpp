#include "core/test_support.hpp"
#include "check_waits.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(std::string_view text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_waits(program,AsmInfo{}));
}
void one(std::string_view text, size_t line, size_t earlier, std::string_view hazard, std::string_view what) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].other==earlier && hits[0].rule=="waits" &&
      hits[0].level==AsmLevel::error && hits[0].message.starts_with(hazard),what);
}
// The hazard crosses a label or a jump.
void across(std::string_view text, size_t line, size_t earlier, std::string_view what) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].other==earlier && hits[0].level==AsmLevel::error,what);
}
// The hazard lies on the way of a taken jump.
void jumped(std::string_view text, size_t line, size_t earlier, std::string_view what) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].other==earlier && hits[0].rule=="waits" &&
      hits[0].level==AsmLevel::report && hits[0].message.contains("jump"),what);
}
const std::string add="        add (8|M0) r10.0<1>:f r12.0<1;1,0>:f 1.0:f\n";
const std::string use="        mul (8|M0) r14.0<1>:f r10.0<1;1,0>:f r16.0<1;1,0>:f";
std::string filler(size_t count) {
  std::string s;
  for (size_t i=0;i<count;++i) s+="        add (8|M0) r"+std::to_string(40+i)+".0<1>:f r60.0<1;1,0>:f 1.0:f\n";
  return s;
}
// dense_q5k_gdn_verify until 4eb24bd4: each `and` of the unpacking is read eight instructions later.
std::string unpacking(std::string_view wait) {
  std::string s;
  for (int r=26;r<34;++r)
    s+="        and (8|M0) r"+std::to_string(r)+".0<1>:ud r"+std::to_string(r)+".0<1;1,0>:ud 0x10101010:ud\n";
  return s+std::string(wait)+"        bfn.0xF8 (8|M0) r10.0<1>:ud r6.0<1;0>:ud r95.0<0;0>:ud r26.0<1>:ud\n";
}
}

int main() {
  // A message and a `dpas` take no place in a pipe, and the registers they send are read all the same.
  const std::string sent="(W) send.ugm (8|M0) null r10 null:0 0x0 0x02000504";
  const std::string matrix="        dpas.8x8 (8|M0) r20.0:f r30.0:f r10.0:hf r40.0:hf";
  one(add+sent,2,1,"read after write","the source of a send");
  test_require(scan(add+sent+" {A@1}").empty() && scan(add+sent+" {F@1,$2}").empty(),"a send that waits");
  one(add+matrix,2,1,"read after write","a source of a dpas");
  test_require(scan(add+matrix+" {F@1,$2}").empty(),"a dpas that waits");
  test_require(scan(add+"(W) send.ugm (8|M0) r10 r60 null:0 0x0 0x02100500").empty(),"a send's result is not read");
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
  one(unpacking(""),9,1,"read after write","the eight-instruction wait of dense_q5k_gdn_verify");
  test_require(scan(unpacking("        sync.nop null {A@1}\n")).empty(),"and its fix");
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
  one(add+"// {A@1} and a jmpi in a comment\n\n"+use,4,1,"read after write","a comment");
  // The pipes run on across a label the code runs into and past a jump not taken: Intel's compiler counts the distance in
  // layout order. Such a finding is an error: it is the way the code runs on.
  across(add+"Lnext:\n"+use,3,1,"a label");
  across(add+"(W&f1.0) jmpi Lnext\n"+use+"\nLnext:\n        nop\n",3,1,"the way past a jump");
  across(add+"(f1.0) goto (8|M0) Lnext Lnext\n"+use+"\nLnext:\n        nop\n",3,1,"the way past a goto");
  across(add+"(W&f1.0) jmpi Lnext\nLnext:\n"+use,4,1,"a jump to the next line");
  // The way of a taken jump. Intel's compiler puts no wait on it, and on the Arc 140T the jump gave the time in a probe
  // (studio/_opcodes/wait_jump), alone on the GPU. Compiled kernels have thousands of these, so it is shown only when asked.
  jumped("Ltop:\n"+use+"\n"+filler(11)+add+"(W&f1.0) jmpi Ltop\n",2,14,"a jump back");
  jumped(add+"        jmpi Lnext\nLnext:\n"+use,4,1,"a jump that always leaves");
  jumped(add+"        jmpi La\nLa:\n        jmpi Lb\nLb:\n"+use,6,1,"through a second jump");
  // What a `gather once a chunk` variant of attn_qsa_dual_nvfp4 had before its wait was added by hand.
  const std::string top="        sync.nop null {$8.dst}\n(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r4.1<0;1,0>:ud r6.0<0;1,0>:ud";
  const std::string bottom="\n(W)     mov (1|M0) r4.1<1>:d r77.4<0;1,0>:d\n(W)     jmpi L3120\n";
  jumped("L3120:\n"+top+bottom,3,4,"a counter set before the jump back");
  test_require(scan("L3120:\n        sync.nop null {A@1}\n"+top+bottom).empty(),"and its fix");
  jumped("Ltop:\n"+use+"\n"+add+"(f1.0)  while (8|M0) Ltop\n",2,3,"a while");
  jumped("Ltop:\n"+use+"\n"+add+"(f1.0)  goto.b (8|M0) Ltop Ltop\n",2,3,"a goto back");
  test_require(scan("Ltop:\n"+use+" {F@1}\n"+add+"(W&f1.0) jmpi Ltop\n").empty(),"a wait behind the label");
  test_require(scan("Ltop:\n"+use+"\n"+add+filler(11)+"(W&f1.0) jmpi Ltop\n").empty(),"too far before the jump");
  test_require(scan(add+"(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\nLnext:\n"+use).empty(),"the thread's end");
  test_require(scan(add+"(W&f1.0) jmpi Lnext {A@1}\nLnext:\n"+use).empty(),"a jump that waits");
  // A jump is an instruction of the integer pipe and takes a place in its count (isJEUPipeInstructionXe in IGC).
  const std::string moved="        mov (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud\n        join (8|M0) Lnext\nLnext:\n";
  const std::string read="        mov (8|M0) r14.0<1>:ud r10.0<1;1,0>:ud";
  test_require(scan(moved+read+" {I@2}").empty() && scan(moved+read+" {I@1}").empty(),"the writer is the second last");
  test_require(scan(moved+read+" {I@3}").size()==1,"and not the third last");
  // The same count on the way of a taken jump: the writer is the second last behind it.
  const std::string set="(W)     mov (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud\n(W)     jmpi Lnext\nLnext:\n";
  jumped(set+read+" {I@3}",4,1,"a distance that skips the writer");
  test_require(scan(set+read+" {I@2}").empty() && scan(set+read+" {I@1}").empty(),"the writer, or a later one");
  // Overwritten in between: only the later write matters, and it is covered.
  test_require(scan(add+add+use+" {F@1}").empty(),"the later write is covered");
  // The hardware tracks a0: Intel's compiler gives it no wait below Xe2, and shipped kernels read it right after writing it.
  const std::string pointer="(W)     add (1|M0) a0.0<1>:ud r5.0<0;1,0>:ud 0x40:uw\n";
  test_require(scan(pointer+"        add (8|M0) r14.0<1>:f r[a0.0]<1;1,0>:f 1.0:f").empty(),"an indirect source after its address");
  test_require(scan("        add (8|M0) r14.0<1>:f r[a0.0]<1;1,0>:f 1.0:f\n"+pointer).empty(),"the write after the read is the pointer rule's");
  one("(W)     mov (8|M0) r50.0<1>:ud acc0.0<1;1,0>:ud\n"+add+use,3,2,"read after write","an accumulator nothing wrote");
  // Intel's compiler waits for a read of a flag from no pipe (`Only need track GRF` in IGC's SWSB_G4IR.cpp); only a write must
  // not overtake it, from another pipe. An accumulator read across pipes takes a wait.
  const std::string compare="        cmp (8|M0) (lt)f0.0 null<1>:f r20.0<1;1,0>:f 0:f\n";
  const std::string guarded="(f0.0)  mov (8|M0) r14.0<1>:ud r16.0<1;1,0>:ud";
  const std::string flag="(W)     mov (1|M0) r14.0<1>:uw f0.0<0;1,0>:uw";
  test_require(scan(compare+flag).empty(),"a flag read as a register");
  test_require(scan("        cmp (8|M0) (lt)f0.0 null<1>:ud r20.0<1;1,0>:ud 0:uw\n"+flag).empty(),"within a pipe");
  test_require(scan(compare+guarded).empty() && scan(compare+"(W&f0.0) jmpi Lnext\nLnext:\n").empty(),"a predicate, a jump");
  test_require(scan(compare+"(W)     mov (1|M0) r14.0<1>:uw f0.1<0;1,0>:uw").empty(),"another flag");
  test_require(scan("        sel (8|M0) (lt)f0.0 r20.0<1>:f r22.0<1;1,0>:f r24.0<1;1,0>:f\n"+flag).empty(),"sel writes no flag");
  const std::string refill="        cmp (8|M0) (lt)f0.0 null<1>:f r30.0<1;1,0>:f 0:f";
  one(guarded+"\n"+refill,2,1,"write after read","a compare overtakes a predicate");
  test_require(scan(guarded+"\n"+refill+" {I@1}").empty(),"and its wait");
  // An instruction guarded by the flag it writes is held back for the read, so its write cannot come first.
  const std::string low="        and (8|M0) (ne)f0.0 null<1>:ud r20.0<1;1,0>:ud 1:ud\n";
  const std::string narrowed="(f0.0)  cmp (8|M0) (eq)f0.0 null<1>:f r30.0<1;1,0>:f 0:f";
  test_require(scan(low+narrowed).empty(),"guarded by the flag it writes");
  one(low+refill,2,1,"write after write","two pipes write one flag");
  const std::string product="        mul (8|M0) acc0.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f\n";
  one(product+"        mov (8|M0) r14.0<1>:ud acc0.0<1;1,0>:ud",2,1,"read after write","an accumulator across pipes");
  test_require(scan(product+"        add (8|M0) r14.0<1>:f acc0.0<1;1,0>:f 1.0:f").empty(),"an accumulator within a pipe");
  one("        addc (8|M0) r14.0<1>:ud r20.0<1;1,0>:ud r22.0<1;1,0>:ud {AccWrEn}\n"
      "        add (8|M0) r16.0<1>:f acc0.0<1;1,0>:f 1.0:f",2,1,"read after write","a carry the line does not name");
  return 0;
}
