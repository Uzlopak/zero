#include "core/test_support.hpp"
#include "check_tokens.hpp"
#include <algorithm>
#include <format>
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
  // A compare gives the same answer wherever it is made, until the value is written.
  const auto over=[](const std::string& what) {
    return "(W) cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud "+what+":ud\n";
  };
  const std::string change="(W) mov (1|M0) r0.4<1>:ud 0x0:ud\n";
  const auto skipped=[&](const std::string& loads, const std::string& waits, const std::string& between="") {
    return over(loads)+"(W&~f0.1) jmpi LnoLoad\n"+load+"LnoLoad:\n"+between+over("7")+over(waits)+
        "(W&~f0.1) jmpi LnoWait\nsync.allwr\nLnoWait:\n"+read20+"sync.allwr\n"+end;
  };
  test_require(!hazards(skipped("1","1")),"a load and its wait under the same compare");
  test_require(!hazards(skipped("3","1")),"more than three is more than one");
  test_require(hazards(skipped("1","3")),"more than one is not more than three");
  // Unsigned, -4 is a huge bound.
  test_require(hazards(skipped("4","-4")),"a negative bound of an unsigned value");
  test_require(hazards(skipped("1","1",change)),"the value is changed between the compares");
  test_require(!hazards("(W&f0.0) jmpi LNext\n"+change+"LNext:\n"+skipped("1","1")),"changed before the first compare");
  // The flag keeps the old answer, so the wait behind it goes the way the load did.
  test_require(!hazards(over("1")+"(W&~f0.1) jmpi LnoLoad\n"+load+"LnoLoad:\n"+change+
      "(W&~f0.1) jmpi LnoWait\nsync.allwr\nLnoWait:\n"+read20+"sync.allwr\n"+end),"the flag of the old value");
  // A constant written to a value answers the compares of it.
  const auto after=[&](const std::string& writes, const std::string& asks) {
    return writes+load+"(W) cmp (1|M0) "+asks+" null<1>:ud r6.4<0;1,0>:ud 0:uw\n(W&f0.0) jmpi LNoWait\nsync.allwr\nLNoWait:\n"+
        read20+"sync.allwr\n"+end;
  };
  const std::string zero="(W) mov (1|M0) r6.4<1>:ud 0:uw\n";
  clean(after(zero,"(ne)f0.0"),"a value just written as zero is not anything else");
  found(after(zero,"(eq)f0.0"),"it is zero");
  found(after("(W) mov (1|M0) r6.4<1>:ud 1:uw\n","(ne)f0.0"),"another constant");
  clean(after("(W) mov (1|M0) r6.4<1>:ud 1:uw\n","(eq)f0.0"),"is not zero");
  found(after("mov (1|M0) r6.4<1>:ud 0:uw\n","(ne)f0.0"),"a write a lane may skip");
  found(after("(W&f0.1) mov (1|M0) r6.4<1>:ud 0:uw\n","(ne)f0.0"),"a write under a flag");
  found(after("(W) mov (1|M0) r6.9<1>:uw 0:uw\n","(ne)f0.0"),"half of the value only");
  // Every lane of a wide compare of one value gets the same answer.
  auto wide=skipped("1","1");
  wide.replace(wide.find("cmp (1|M0)"),10,"cmp (16|M0)");
  test_require(!hazards(wide),"a compare in 16 lanes");
  // A compare under its own flag is an `or`: a load under it is waited for where either side holds.
  const auto either=[&](const std::string& second) {
    const auto over2="(W) cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 2:uw\n";
    const auto under3=[](const std::string& bound) { return "cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud "+bound+":uw\n"; };
    return over2+("(W&~f0.0) "+under3("3"))+"(W&~f0.0) jmpi LnoLoad\n"+load+"LnoLoad:\n"+over2+
        "(W&~f0.0) jmpi Lsecond\nsync.allwr\n(W) jmpi Lwaited\nLsecond:\n(W) "+under3(second)+
        "(W&~f0.0) jmpi Lwaited\nsync.allwr\nLwaited:\n"+read20+"sync.allwr\n"+end;
  };
  clean(either("3"),"waited for on both sides of an or");
  found(either("2"),"the second side asks less than it loaded for");
  // Below a bound before a constant is added is below the bound plus the constant after.
  const auto counted=[&](const std::string& step, const std::string& asks) {
    return "(W) cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud 3:uw\n(W&~f0.0) jmpi LnoLoad\n"+load+"LnoLoad:\n"
        "(W) add (1|M0) r5.5<1>:ud r5.5<0;1,0>:ud "+step+":uw\n(W) cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud "+asks+
        ":uw\n(W&~f0.0) jmpi LnoWait\nsync.allwr\nLnoWait:\n"+read20+"sync.allwr\n"+end;
  };
  clean(counted("1","4"),"one more than below three is below four");
  clean(counted("1","5"),"and below five");
  found(counted("1","3"),"but not below three");
  found(counted("2","4"),"two more is not below four");
  // A countdown that loads ahead when there is a next round and goes round while one is left: above a bound before a
  // constant is subtracted is above the bound less the constant after, so the loop is not left with the load under way.
  const auto countdown=[&](const std::string& loads, const std::string& step, const std::string& goes,
      const std::string& wait="sync.allwr\n", const std::string& between="", const std::string& type="d") {
    const auto asks=[&](const std::string& bound) {
      return "(W) cmp (8|M0) (gt)f0.1 null<1>:"+type+" r3.5<0;1,0>:"+type+" "+bound+":w\n";
    };
    return "(W) mov (1|M0) r3.5<1>:"+type+" 8:"+type+"\nLloop:\n"+wait+read20+asks(loads)+"(W&~f0.1) jmpi LnoLoad\n"+load+
        "LnoLoad:\n(W) add (1|M0) r3.5<1>:"+type+" r3.5<0;1,0>:"+type+" "+step+"\n"+between+asks(goes)+
        "(W&f0.1) jmpi Lloop\n(W) mov (8|M0) r20.0<1>:ud 0x0:ud\n"+end;
  };
  clean(countdown("1","-1:w","0"),"a next round after this one");
  clean(countdown("1","-1:w","0","sync.allwr\n","","ud"),"counted unsigned");
  clean(countdown("2","-2:w","0"),"two a round");
  clean(countdown("3","-1:w","1"),"with a round to spare");
  found(countdown("0","-1:w","0"),"a load in the last round");
  found(countdown("1","-2:w","0"),"two are taken off");
  found(countdown("1","-1:w","1"),"the loop asks for more than is left");
  found(countdown("1","-1:uw","0"),"an unsigned word is not minus one");
  found(countdown("1","-1:w","0",""),"nothing waits in the loop");
  found(countdown("1","-1:w","0","sync.allwr\n","(W) mov (1|M0) r3.5<1>:d r3.4<0;1,0>:d\n"),"the count is written again");
  // A load before a loop, waited for in odd rounds and sent again there for the odd round after. Counted from a constant,
  // the rounds are known one by one, and so is which one the loop leaves after.
  const auto alternating=[&](const std::string& start, const std::string& rounds, const std::string& again) {
    return "(W) mov (1|M0) r4.3<1>:ud "+start+"\n"+load+"LRound:\n"
        "(W) and (1|M0) (eq)f0.1 null<1>:ud r4.3<0;1,0>:ud 1:uw\n(W&f0.1) jmpi LEven\nsync.allwr\n"
        "(W) cmp (1|M0) (lt)f0.0 null<1>:ud r4.3<0;1,0>:ud "+again+":uw\n(W&f0.0) send.ugm (1|M0) r20 r10 null:0 0x0 0x02100500 {$1}\n"
        "LEven:\n(W) add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud 1:uw\n(W) cmp (1|M0) (lt)f0.1 null<1>:ud r4.3<0;1,0>:ud "+rounds+
        ":uw\n(W&f0.1) jmpi LRound\n"+read20+"sync.allwr\n"+end;
  };
  clean(alternating("0:ud","16","14"),"the last round is odd and sends nothing");
  found(alternating("0:ud","16","16"),"the last round sends again");
  found(alternating("0:ud","17","16"),"the last round is even and does not wait");
  found(alternating("r1.0<0;1,0>:ud","16","14"),"a counter from the header");
  clean(alternating("1:ud","16","14"),"counted from one");
  found(alternating("0:ud","1001","1000"),"past the values followed, any round may be the last");
  // A write through an address register that starts at a constant and only grows leaves what lies below alone.
  const auto through=[&](const std::string& starts) {
    auto text=alternating("0:ud","16","14");
    text.insert(text.find("(W) add (1|M0) r4.3"),"(W) add (1|M0) a0.2<1>:uw a0.2<0;1,0>:uw 32:uw\n"
        "(W) mov (8|M0) r[a0.2,-256]<2>:uw r168.0<2;1,0>:uw\n");
    return "(W) mov (1|M0) a0.2<1>:uw "+starts+"\n"+text;
  };
  clean(through("1280:uw"),"far above the counter");
  clean(through("448:uw"),"just above the counter");
  found(through("384:uw"),"from below the counter on");
  found(through("r1.0<0;1,0>:uw"),"an address from the header");
  // The register held a descriptor before it became an address: what it can hold follows the order of the program.
  clean("(W) mov (1|M0) a0.1<1>:ud r2.0<0;1,0>:ud\n"+through("1280:uw"),"a descriptor in it earlier");
  auto later=through("1280:uw");
  later.insert(later.find("(W) add (1|M0) a0.2"),"(W) mov (1|M0) a0.1<1>:ud r2.0<0;1,0>:ud\n");
  found(later,"a descriptor in it between the start and the write");
  // Six loads, each waited for under its own compare, are 64 ways to arrive between them: all are told apart.
  std::string loads, waits;
  for (int i=0; i<6; ++i) {
    const auto compare=std::format("(W) cmp (1|M0) (gt)f0.1 null<1>:ud r1.{}<0;1,0>:ud 0:uw\n(W&~f0.1) jmpi Lskip",i);
    loads+=std::format("{}{}\n(W) send.ugm (1|M0) r{} r10 null:0 0x0 0x02100500 {{${}}}\nLskip{}:\n",compare,i,20+i,i,i);
    waits+=std::format("{}w{}\nsync.allwr (${})\nLskipw{}:\n(W) mov (8|M0) r30.0<1>:ud r{}.0<1;1,0>:ud\n",compare,i,i,i,20+i);
  }
  clean(loads+waits+"sync.allwr\n"+end,"six loads under six compares");
  // Every value compared doubles what a route can know, so past a number of routes the answers are dropped.
  std::string many;
  for (int i=0; i<24; ++i)
    many+=std::format("(W) cmp (1|M0) (gt)f0.1 null<1>:ud r{}.{}<0;1,0>:ud 0:uw\n(W&~f0.1) jmpi Lmany{}\n"
        "(W) mov (1|M0) r100.0<1>:ud 0x0:ud\nLmany{}:\n",1+i/8,i%8,i,i);
  found(many+load+read20+end,"a hazard behind many compares");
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
  // A `math` without a token cannot be waited for, and no distance wait reaches its unit: whatever touches its result
  // is wrong, with any wait in between.
  const std::string inv="(W) math.inv (1|M0) r40.7<1>:f r41.0<0;1,0>:f {A@1}\n";
  const std::string take="(W) mov (1|M0) r30.0<1>:f r40.7<0;1,0>:f {@1}\n";
  const auto early=scan(inv+"sync.allwr\n"+take+end);
  test_require(early.size()==1 && early[0].rule=="tokens" && early[0].level==AsmLevel::error && early[0].line==3 &&
      early[0].other==1 && early[0].message=="reads r40, result of the math without a token (line 1)","a math without a token");
  test_require(level(inv+"(W) mov (1|M0) r40.7<1>:f 0.0:f\n"+end)==AsmLevel::error,"its result rewritten");
  test_require(level(inv+"(W&f0.0) jmpi LNext\nLNext:\n"+take+end)==AsmLevel::error,"read behind a jump");
  // The next register, a result nobody touches, and a source that is read after a full rewrite of another register.
  clean(inv+"(W) mov (1|M0) r30.0<1>:f r41.0<0;1,0>:f\n"+end,"beside the math result");
  test_require(scan(inv+end).empty(),"a result nobody touches");
  clean("(W) math.inv (1|M0) r40.7<1>:f r41.0<0;1,0>:f {@1,$10}\nsync.nop null {$10.dst}\n"+take+end,"with a token");
  // In a macro the last instruction's token covers the ones without.
  const std::string part="math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {Atomic}\n";
  const std::string last="math.invm (8|M0) (eo)f0.0 r51.mme1<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$0}\n";
  const std::string use="mov (8|M0) r30.0<1>:f r50.0<1;1,0>:f\n";
  clean(part+last+"sync.nop null {$0.dst}\n"+use+end,"a macro waited by its last token");
  found(part+last+use+"sync.allwr\n"+end,"a macro read before its wait");
  // A fence on shared memory is sent only after the loads from it have come: Intel's compiler waits for them on this chip.
  const std::string shared="(W) send.slm (1|M0) r20 r10 null:0 0x0 0x02100500 {$1}\n";
  const auto fence=[](std::string_view memory, std::string_view token) {
    return "(W) send."+std::string(memory)+" (1|M0) r40 r12 null:0 0x0 0x0210001F {"+std::string(token)+"}\n"
        "sync.nop null {"+std::string(token)+".dst}\n";
  };
  const auto early_fence=registers(shared+fence("slm","$5")+"sync.allwr\n"+end);
  test_require(early_fence.size()==1 && early_fence[0].level==AsmLevel::warning && early_fence[0].line==2 && early_fence[0].other==1 &&
      early_fence[0].message.find("shared memory while the load of $1")!=std::string::npos,"a fence with a load under way");
  found(shared+"sync.nop null {$1.src}\n"+fence("slm","$5")+"sync.allwr\n"+end,"its address read is not enough");
  clean(shared+"sync.nop null {$1.dst}\n"+fence("slm","$5")+end,"the load waited for");
  clean(shared+fence("slm","$1")+end,"the fence takes the load's token");
  clean(shared+fence("ugm","$5")+"sync.allwr\n"+end,"a fence on another memory");
  clean(load+fence("slm","$5")+"sync.allwr\n"+end,"a load from another memory");
  clean(shared+"(W) send.slm (1|M0) null r11 r12:1 0x0 0x02000504 {$4}\nsync.allwr\n"+end,"a store is no fence");
  // Where some route does wait, as for loads ahead that the last round of a loop skips, it is only a report.
  const auto one_route=scan(shared+"(W&f0.0) jmpi LFence\nsync.nop null {$1.dst}\nLFence:\n"+fence("slm","$5")+"sync.allwr\n"+end);
  test_require(std::ranges::count_if(one_route,[](const Finding& f) {
    return f.level==AsmLevel::report && f.message.find("fences shared memory")!=std::string::npos;
  })==1,"waited on one route");
  // Intel's compiler makes a read wait for the whole register a math writes on this chip, not only for those dwords.
  const std::string one_lane="(W) math.inv (1|M0) r5.5<1>:f r4.0<0;1,0>:f {$3}\n";
  const std::string beside="(W) mov (1|M0) r5.6<1>:f r4.1<0;1,0>:f\n";
  const auto partial=[](const std::string& text) {
    auto reports=scan(text+"sync.allwr\n"+end);
    std::erase_if(reports,[](const Finding& f) { return f.message.find("is still writing")==std::string::npos; });
    return reports;
  };
  const std::string read_beside="(W) mov (1|M0) r30.0<1>:ud r5.0<0;1,0>:ud\n";
  const auto soon=partial(one_lane+read_beside);
  test_require(soon.size()==1 && soon[0].line==2 && soon[0].other==1 && soon[0].level==AsmLevel::report &&
      soon[0].rule=="tokens" && soon[0].message.starts_with("reads r5"),"a read beside the result");
  // Only reads: the compiler's own code writes beside a running math.
  test_require(partial(one_lane+beside).empty(),"a write beside the result");
  test_require(partial(one_lane+"(W) math.inv (1|M0) r5.6<1>:f r4.1<0;1,0>:f {$4}\n").empty(),"another math beside it");
  test_require(partial(one_lane+"(W) mov (1|M0) r5.6<1>:f r5.0<0;1,0>:f\n").size()==1,"a write beside that reads beside");
  test_require(partial("math.inv (8|M0) r5.0<1>:hf r4.0<1;1,0>:hf {$3}\n(W) mov (1|M0) r30.0<1>:ud r5.7<0;1,0>:ud\n").size()==1,
      "beside eight half floats");
  test_require(partial(one_lane+"sync.nop null {$3.dst}\n"+read_beside).empty(),"after the wait");
  test_require(partial(one_lane+"(W) mov (1|M0) r30.0<1>:ud r6.0<0;1,0>:ud\n").empty(),"another register");
  test_require(partial(math+"(W) mov (1|M0) r30.0<1>:ud r41.0<0;1,0>:ud\n").empty(),"beside a source");
  // Where some route does wait, this cannot rule out that it is the one taken: nothing is said.
  test_require(partial(one_lane+"(W&f0.0) jmpi LRead\nsync.nop null {$3.dst}\nLRead:\n"+read_beside).empty(),
      "waited on one route");
  test_require(partial(one_lane+"(W&f0.0) jmpi LRead\nLRead:\n"+read_beside).size()==1,"a jump with no wait on either route");
  // The result itself is the ordinary hazard, said once.
  test_require(partial(one_lane+"(W) mov (2|M0) r30.0<1>:ud r5.4<1;1,0>:ud\n").empty() &&
      registers(one_lane+"(W) mov (2|M0) r30.0<1>:ud r5.4<1;1,0>:ud\nsync.allwr\n"+end).size()==1,"the result itself");
  // What cannot be checked is reported.
  const auto indirect=scan("mov (8|M0) r1.0<1>:f r[a0.0]<1;1,0>:f\n"+end);
  test_require(indirect.size()==1 && indirect[0].level==AsmLevel::report,"an indirect operand is not checked");
  return 0;
}
