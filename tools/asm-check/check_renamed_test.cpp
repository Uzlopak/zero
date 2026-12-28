#include "core/test_support.hpp"
#include "check_renamed.hpp"
#include <string>
using namespace zero;

namespace {
RenameReport scan(const std::string& before, const std::string& after) {
  const auto a=test_value(parse_asm(before)), b=test_value(parse_asm(after));
  return test_value(check_renamed(a,b));
}
size_t errors(const std::string& before, const std::string& after) {
  return size_t(std::ranges::count(scan(before,after).findings,AsmLevel::error,&Finding::level));
}
void same(const std::string& before, const std::string& after, std::string_view what) { test_require(!errors(before,after),what); }
void differs(const std::string& before, const std::string& after, std::string_view what) { test_require(errors(before,after),what); }

std::string mov(uint32_t to, uint32_t from, std::string_view head="(W) ") {
  return std::string(head)+"mov (8|M0) r"+std::to_string(to)+".0<1>:f r"+std::to_string(from)+".0<1;1,0>:f\n";
}
std::string imm(uint32_t to, uint32_t value, std::string_view head="(W) ") {
  return std::string(head)+"mov (8|M0) r"+std::to_string(to)+".0<1>:ud "+std::to_string(value)+":ud\n";
}
std::string add(uint32_t to, uint32_t a, uint32_t b, std::string_view head="(W) ") {
  return std::string(head)+"add (8|M0) r"+std::to_string(to)+".0<1>:f r"+std::to_string(a)+".0<1;1,0>:f r"+
      std::to_string(b)+".0<1;1,0>:f\n";
}
std::string load(uint32_t to, uint32_t at) {
  return "(W) send.ugm (1|M0) r"+std::to_string(to)+" r"+std::to_string(at)+" null:0 0x0 0x02100500 {$1}\nsync.allwr\n";
}
std::string store(uint32_t at, uint32_t data) {
  return "(W) send.slm (8|M0) null r"+std::to_string(at)+" r"+std::to_string(data)+":1 0x0 0x02000504 {$2}\nsync.allwr\n";
}
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
}

int main() {
  const std::string plain=imm(10,1)+imm(11,2)+add(12,10,11)+store(13,12)+end;
  same(plain,plain,"the same file");
  const std::string renamed=imm(20,1)+imm(11,2)+add(22,20,11)+store(13,22)+end;
  same(plain,renamed,"two values under other names");
  const auto report=scan(plain,renamed);
  test_require(report.renamed==3 && report.compared && !report.copies_before && !report.copies_after,"what was counted");
  differs(plain,imm(20,1)+imm(11,2)+add(22,10,11)+store(13,22)+end,"a source left under the old name");
  differs(plain,imm(10,1)+imm(10,2)+add(12,10,10)+store(13,12)+end,"a value written over one that is still needed");
  const auto wrong=scan(plain,imm(10,1)+imm(11,2)+add(12,10,11)+store(13,11)+end);
  test_require(wrong.findings.size()==1 && wrong.findings[0].line==4 && wrong.findings[0].other==4 &&
      wrong.findings[0].message=="source 2 (r11) has what line 2 wrote; before, what line 3 wrote","the message");

  // Plain copies may go or come.
  const std::string copied=imm(10,1)+add(12,10,10)+mov(30,12)+store(13,30)+end;
  same(copied,imm(10,1)+add(30,10,10)+store(13,30)+end,"a copy dropped");
  same(imm(10,1)+add(30,10,10)+store(13,30)+end,copied,"a copy added");
  test_require(scan(copied,imm(10,1)+add(30,10,10)+store(13,30)+end).copies_before==1,"the copy counted");
  differs(copied,imm(10,1)+add(31,10,10)+store(13,30)+end,"a copy dropped, its source under the wrong name");
  // A converting or predicated mov is no plain copy.
  const std::string convert="(W) mov (8|M0) r30.0<1>:d r12.0<1;1,0>:f\n";
  same(add(12,10,10)+convert+store(13,30)+end,add(14,10,10)+"(W) mov (8|M0) r30.0<1>:d r14.0<1;1,0>:f\n"+store(13,30)+end,
      "a conversion renamed");

  // Messages: the address, the result and the data, each under its own length.
  const std::string read=imm(10,64)+load(20,10)+store(13,20)+end;
  same(read,imm(11,64)+load(21,11)+store(13,21)+end,"a load's address and result");
  differs(read,imm(11,64)+load(21,11)+store(13,20)+end,"a load's result left");
  differs(read,imm(11,64)+load(21,10)+store(13,21)+end,"a load's address left");

  // What the thread starts with keeps its register.
  differs(add(12,2,2)+store(13,12)+end,add(12,3,3)+store(13,12)+end,"another register of the payload");

  // Waits may move.
  same(plain,imm(10,1)+"sync.nop null\n"+imm(11,2)+add(12,10,11)+store(13,12)+end,"a wait added");

  // A loop carries a value around.
  const auto loop=[](uint32_t sum, uint32_t inside) {
    return imm(sum,0)+"LTop:\n"+add(sum,sum,inside)+"(W&f0.0) jmpi LTop\n"+store(13,sum)+end;
  };
  same(loop(10,11),loop(20,11),"a loop's sum renamed");
  differs(loop(10,11),imm(10,0)+"LTop:\n"+add(20,10,11)+"(W&f0.0) jmpi LTop\n"+store(13,20)+end,"a sum that no longer goes around");

  // Labels may change their names, flags their numbers.
  same("(W&f0.0) jmpi LA\n"+imm(10,1)+"LA:\n"+store(13,10)+end,"(W&f0.0) jmpi LB\n"+imm(10,1)+"LB:\n"+store(13,10)+end,"a label");
  const auto flags=[](std::string_view set, std::string_view used) {
    return "(W) cmp (8|M0) (lt)"+std::string(set)+" null<1>:ud r1.0<0;1,0>:ud 0x4:uw\n(W) cmp (8|M0) (gt)f1.1 null<1>:ud r1.1<0;1,0>:ud 0x4:uw\n"
        "("+std::string(used)+") mov (8|M0) r10.0<1>:ud 0x1:ud\n"+store(13,10)+end;
  };
  same(flags("f0.0","f0.0"),flags("f1.0","f1.0"),"a flag renamed");
  differs(flags("f0.0","f0.0"),flags("f1.0","f0.0"),"a flag renamed at its write only");

  // Lanes part at a goto. r60 holds `a`; some lanes write `b` over it. A (W) write between the two runs for all eight
  // lanes, so it must not take r60: the lanes that skipped still need `a` there.
  const auto parted=[](uint32_t temporary) {
    return imm(60,1)+"(f0.0) goto (8|M0) LJoin LJoin\n"+imm(temporary,7)+store(13,temporary)+imm(60,2,"")+
        "LJoin:\njoin (8|M0) LNext\nLNext:\n"+store(13,60)+end;
  };
  same(parted(70),parted(71),"a temporary in a free register");
  differs(parted(70),parted(60),"a temporary over the value the waiting lanes hold");
  same(imm(60,1)+"(f0.0) goto (8|M0) LJoin LJoin\n"+imm(61,2,"")+store(13,61)+"LJoin:\n"+end,
      imm(60,1)+"(f0.0) goto (8|M0) LJoin LJoin\n"+imm(62,2,"")+store(13,62)+"LJoin:\n"+end,"inside the stretch only");

  // A constant is one value, whichever instruction wrote it and into whichever part.
  const auto zeros=[](uint32_t second, uint32_t first_sum, uint32_t second_sum) {
    return imm(10,0)+imm(12,second)+add(14,first_sum,2)+add(15,second_sum,2)+store(13,14)+store(13,15)+end;
  };
  same(zeros(0,10,12),zeros(0,12,10),"two registers of zeros swapped");
  differs(zeros(1,10,12),zeros(1,12,10),"two constants swapped");
  const auto wide=[](std::string_view from) {
    return "(W) mov (16|M0) r10.0<1>:f 0.0:f\n(W) mov (16|M0) r12.0<1>:f 0.0:f\n(W) mov (8|M0) r20.0<1>:d "+std::string(from)+
        "<1;1,0>:f\n"+store(13,20)+end;
  };
  same(wide("r10.0"),wide("r13.0"),"the upper half of another block of zeros");

  // A part of the same write under the same line is told apart in words.
  const std::string part="(W) mov (1|M0) r30.0<1>:d r1.7<0;1,0>:d\n"+store(13,30)+end;
  const std::string other_part="(W) mov (1|M0) r30.0<1>:d r1.1<0;1,0>:d\n"+store(13,30)+end;
  const auto swapped=scan(part,other_part);
  test_require(!swapped.findings.empty() &&
      swapped.findings[0].message=="source 2 (r30) has another part of what r1 held at the start than before","another part");

  // Anything but a name or a plain copy is refused.
  const auto a=test_value(parse_asm(plain));
  const std::string other=imm(10,1)+imm(11,3)+add(12,10,11)+store(13,12)+end;
  const auto b=test_value(parse_asm(other));
  test_require(!check_renamed(a,b),"another immediate");
  const std::string shorter=imm(10,1)+add(12,10,10)+store(13,12)+end;
  const auto c=test_value(parse_asm(shorter));
  test_require(!check_renamed(a,c),"an instruction gone");

  // What goes through a0 is not followed, and said so.
  const std::string indirect="(W) mov (8|M0) r10.0<1>:ud r[a0.0]<1,0>:ud\n"+store(13,10)+end;
  const auto through=scan(indirect,indirect);
  test_require(through.findings.size()==1 && through.findings[0].level==AsmLevel::warning && through.findings[0].line==1,"a0");
}
