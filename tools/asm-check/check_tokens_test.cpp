#include "core/test_support.hpp"
#include "check_tokens.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(std::string_view text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_tokens(program,AsmInfo{}));
}
// The findings about a register: no reports, and not the warning about loads open at the end.
std::vector<Finding> registers(std::string_view text) {
  auto found=scan(text);
  std::erase_if(found,[](const Finding& f) { return f.level==AsmLevel::report || f.message.find("load open")!=std::string::npos; });
  return found;
}
size_t hazards(std::string_view text) { return registers(text).size(); }
void clean(const std::string& text, std::string_view what) { test_require(!hazards(text),what); }
void found(const std::string& text, std::string_view what) { test_require(hazards(text),what); }

// send: one source register at r10 (mlen 1), one result register at r20 (rlen 1).
const std::string body="send.ugm (1|M0) r20 r10 null:0 0x0 0x02100500 {$1}\n";
const std::string load="(W) "+body;
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
const std::string write10="(W) mov (8|M0) r10.0<1>:ud 0x0:ud\n";
const std::string read20="(W) mov (8|M0) r30.0<1>:ud r20.0<1;1,0>:ud\n";
const std::string math="math.exp (8|M0) r40.0<1>:f r41.0<1;1,0>:f {$2}\n";
const std::string dpas="dpas.8x8 (8|M0) r16:f null:f r48:hf r56.0:hf {$3}\n";
}

int main() {
  found(load+write10+end,"a source rewritten");
  clean(load+"sync.nop null {$1.src}\n"+write10+"sync.nop null {$1.dst}\n"+end,"a source rewritten after .src");
  found(load+read20+end,"a result read");
  found(load+"sync.nop null {$1.src}\n"+read20+"sync.nop null {$1.dst}\n"+end,"a result read after .src only");
  clean(load+"sync.nop null {$1.dst}\n"+read20+end,"a result read after .dst");
  clean(load+"sync.allrd\n"+write10+"sync.allwr\n"+end,"all sources waited");
  clean(load+"(W) send.ugm (1|M0) r21 r11 null:0 0x0 0x02100500 {$1}\n"+write10+"sync.allwr\n"+end,"the token taken over");
  found(load+"(W&f0.0) jmpi LRead\nsync.nop null {$1.dst}\nLRead:\n"+read20+end,"a wait on one path only");
  found("LLoop:\n"+write10+load+"(f0.0) while (8|M0) LLoop\nsync.allwr\n"+end,"the wait of the round before");
  clean(load+"(W) send.ugm (1|M0) r10 r11 null:0 0x0 0x02100500 {$2}\nsync.allwr\n"+end,"the same function overwrites a source");
  found(load+"(W) send.slm (1|M0) r10 r11 null:0 0x0 0x02100500 {$2}\nsync.allwr\n"+end,"another function overwrites a source");
  found(load+"send.ugm (8|M0) r10 r11 null:0 0x0 0x02100500 {$2}\nsync.allwr\n"+end,"the same function with another mask");
  const std::string store="(W) send.slm (1|M0) null r10 r11:1 0x0 0x02000504 {$4}\n";
  clean(store+"(W) send.slm (1|M0) r20 r12 null:0 0x0 0x0210001F {$5}\nsync.nop null {$5.dst}\n"+write10+end,
      "a store source rewritten behind a fence");
  found(store+"(W) send.ugm (1|M0) r20 r12 null:0 0x0 0x0210001F {$5}\nsync.nop null {$5.dst}\n"+write10+end,
      "a store source rewritten behind another memory's fence");
  clean(load+"(W) send.ugm (1|M0) r21 r10 null:0 0x0 0x02100500 {$2}\nsync.nop null {$2.src}\n"+write10+"sync.allwr\n"+end,
      "a later send covers the source");
  found(load+"(W) send.slm (1|M0) r21 r10 null:0 0x0 0x02100500 {$2}\nsync.nop null {$2.src}\n"+write10+"sync.allwr\n"+end,
      "a later send of another function does not");
  clean("(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x02108500 {$1}\n(W) mov (1|M0) r10.1<1>:ud 0x0:ud\nsync.allwr\n"+end,
      "beside a transposed address");
  found("(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x02108580 {$1}\n(W) mov (1|M0) r10.1<1>:ud 0x0:ud\nsync.allwr\n"+end,
      "a transposed address rewritten");
  clean(load+"join (8|M0) LEnd\nsync.nop null {$1.dst}\nLEnd:\n"+read20+end,"a wait behind a join");
  clean("(W&f1.0) "+body+"(W&~f1.0) jmpi LNone\nsync.allwr\nLNone:\n"+read20+end,"a load and its wait skipped under one flag");
  found("(W&f1.0) "+body+"(W) cmp (1|M0) (eq)f1.0 null<1>:ud r1.0<0;1,0>:ud 0:uw\n(W&~f1.0) jmpi LNone\nsync.allwr\nLNone:\n"+read20+end,
      "a wait skipped under a flag written again");
  found(math+"mov (8|M0) r41.0<1>:f 0.0:f\nsync.allwr\n"+end,"a math source rewritten");
  found(dpas+"mov (8|M0) r63.0<1>:f 0.0:f\nsync.allwr\n"+end,"a dpas source rewritten");
  clean(dpas+"mov (8|M0) r64.0<1>:f 0.0:f\nsync.allwr\n"+end,"beside the dpas sources");
  clean("dpasw.8x8 (8|M0) r16:f null:f r48:hf r56.0:hf {$3}\nmov (8|M0) r60.0<1>:f 0.0:f\nsync.allwr\n"+end,"a dpasw holds four rows of src2");
  found("dpas.8x8 (8|M0) r24:f null:f r72:hf r80.0:hf {Atomic}\n"+dpas+"mov (8|M0) r72.0<1>:f 0.0:f\nsync.allwr\n"+end,"a macro source rewritten");

  // A hazard is an error when no route from the message to the use waits for it, whatever way the program takes.
  const auto level=[](const std::string& text) {
    const auto found=registers(text);
    test_require(!found.empty(),text);
    return found[0].level;
  };
  test_require(level(load+"Lnext:\n"+read20+"sync.allwr\n"+end)==AsmLevel::error,"behind a label");
  test_require(level("LLoop:\n"+write10+"sync.nop null {$1.dst}\n"+load+"(W&f0.0) jmpi LLoop\nsync.allwr\n"+end)==AsmLevel::error,
      "the round after, with the wait behind the use");
  test_require(level("(W&f1.0) "+body+"(W&f0.0) jmpi LRead\nsync.nop null {$1.dst}\nLRead:\n"+read20+end)==AsmLevel::warning,
      "a predicated load waited on one route");
  // One fenced store beside the fence's answer is waited for.
  test_require(level(store+"(W) send.slm (1|M0) r20 r12 null:0 0x0 0x0210001F {$5}\n(W&f0.0) jmpi LNext\nsync.nop null {$5.dst}\nLNext:\n"+
      write10+"sync.allwr\n"+end)==AsmLevel::warning,"a fence on one route");
  // A hazard in straight code is real.
  const auto straight=scan(load+read20+end);
  // Two lines: the hazard, and the warning that the load is still open at the end.
  test_require(straight.size()==2 && straight[1].level==AsmLevel::warning &&straight[0].rule=="tokens" && straight[0].level==AsmLevel::error && straight[0].line==2 &&
      straight[0].other==1 && straight[0].message=="reads r20, result of $1 (line 1)","straight code");
  const auto jumped=scan(load+"(W&f0.0) jmpi LRead\nsync.nop null {$1.dst}\nLRead:\n"+read20+end);
  test_require(jumped.size()>=1 && jumped[0].level==AsmLevel::warning && jumped[0].message.find("reads r20")!=std::string::npos &&hazards(load+"(W&f0.0) jmpi LRead\nsync.nop null {$1.dst}\nLRead:\n"+read20+end)==1,"behind a jump");
  // A load still open where the thread ends: often a load ahead nobody needs, so a warning, one for each end.
  const auto open=scan(load+end);
  test_require(open.size()==1 && open[0].level==AsmLevel::warning && open[0].message.find("load open")!=std::string::npos,"an end with a load open");
  const auto ways=scan(load+"(W&f0.0) jmpi LEnd\n(W) send.ugm (8|M0) r40 r30 null:0 0x0 0x02100500 {$2}\nLEnd:\n"+end);
  test_require(ways.size()==1 && ways[0].line==5 && ways[0].message.find("$1")!=std::string::npos &&
      ways[0].message.find("$2")!=std::string::npos,"one finding names every load open at an end");
  // The end message takes its register with it: a message that still reads it may read something else.
  const auto sends=[](const std::string& from) { return "(W) send.ugm (1|M0) null "+from+" r30:1 0x0 0x02000504 {$4}\n"; };
  const std::string allwr="sync.allwr\n";
  const auto left=registers(sends("r127")+end);
  test_require(left.size()==1 && left[0].line==2 && left[0].level==AsmLevel::error && left[0].other==1 &&
      left[0].message=="ends the thread while r127, the end message's register, is the source of $4 (line 1)","a source left open");
  clean(sends("r127")+"sync.nop null {$4.src}\n"+end,"waited for");
  clean(sends("r12")+end,"another register");
  found(sends("r112")+"(W) send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT}\n","r112 as the end register");
  test_require(level(sends("r127")+"(W&f0.0) jmpi LEnd\nsync.nop null {$4.src}\nLEnd:\n"+end)==AsmLevel::warning,"waited on one route");
  // Where the kernel writes the register first, that line is the finding.
  const auto written=registers(sends("r127")+"(W) mov (8|M0) r127.0<1>:ud 0x0:ud\n"+end+allwr);
  test_require(written.size()==1 && written[0].line==2,"one finding, at the write");
  // What cannot be checked is reported.
  const auto indirect=scan("mov (8|M0) r1.0<1>:f r[a0.0]<1;1,0>:f\n"+end);
  test_require(indirect.size()==1 && indirect[0].level==AsmLevel::report,"an indirect operand is not checked");
  return 0;
}
