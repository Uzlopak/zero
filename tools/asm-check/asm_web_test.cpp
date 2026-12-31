#include "core/test_support.hpp"
#include "asm_web.hpp"
#include <string>
using namespace zero;

namespace {
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
std::string imm(uint32_t to) { return "(W) mov (8|M0) r"+std::to_string(to)+".0<1>:f 1.0:f\n"; }
std::string add(uint32_t to, uint32_t a, uint32_t b, std::string_view head="(W) ") {
  return std::string(head)+"add (8|M0) r"+std::to_string(to)+".0<1>:f r"+std::to_string(a)+".0<1;1,0>:f r"+
      std::to_string(b)+".0<1;1,0>:f\n";
}
std::string store(uint32_t data) {
  return "(W) send.slm (8|M0) null r20 r"+std::to_string(data)+":1 0x0 0x02000504 {$2}\nsync.allrd\n";
}
AsmWeb web(const std::string& text, size_t nth, uint32_t reg) {          // the nth instruction, from 1
  const auto program=test_value(parse_asm(text));
  const auto reaches=test_value(asm_a0_reaches(program,128));
  auto webs=test_value(AsmWebs::build(program,reaches,2));                // the thread fills r0 and r1
  return webs.of(nth-1,reg);
}
// The instructions at which a register of the web holds the value.
std::string lines(const AsmWebRegister& r) {
  std::string out;
  for (size_t i=0;i<r.range.size();++i) if (r.range[i]) out+=std::to_string(i+1)+" ";
  return out;
}
}

int main() {
  // From the write to the last read.
  const std::string plain=imm(4)+imm(6)+add(90,4,6)+add(91,6,6)+end;
  const auto one=web(plain,3,4);
  test_require(one.why.empty() && one.registers.size()==1 && one.registers[0].reg==4 && lines(one.registers[0])=="1 2 3 " &&
      one.registers[0].reads==std::set<size_t>{2},"a value");
  // Two values of one register are two webs.
  const std::string twice=imm(4)+add(90,4,4)+imm(4)+add(91,4,4)+end;
  test_require(lines(web(twice,2,4).registers[0])=="1 2 " && lines(web(twice,4,4).registers[0])=="3 4 ","two values");
  // A sum goes round a loop with all its writes and reads.
  const std::string loop=imm(4)+"LTop:\n"+add(4,4,6)+"(W&f0.0) jmpi LTop\n"+add(90,4,4)+end;
  const auto sum=web(loop,2,4);
  test_require(sum.why.empty() && lines(sum.registers[0])=="1 2 3 4 " && sum.registers[0].reads==std::set<size_t>{1,3},
      "a loop");
  // A store may still read the register behind its send.
  const std::string sent=imm(4)+store(4)+end;
  test_require(lines(web(sent,2,4).registers[0])=="1 2 ","until its source is waited for");
  const std::string late=imm(4)+"(W) send.slm (8|M0) null r20 r4:1 0x0 0x02000504 {$2}\n"+imm(8)+imm(9)+"sync.allrd\n"+end;
  test_require(lines(web(late,2,4).registers[0])=="1 2 3 4 ","a wait later");
  // Registers that a message takes together move together.
  const std::string block=imm(4)+imm(5)+"(W) send.slm (8|M0) null r20 r4:2 0x0 0x02000504 {$2}\nsync.allrd\n"+add(90,4,4)+end;
  const auto both=web(block,5,4);
  test_require(both.why.empty() && both.registers.size()==2 && both.registers[0].reg==4 && both.registers[1].reg==5,"a block");
  // What cannot move says why.
  test_require(web(add(90,1,4)+end,1,1).why=="holds what the thread started with","the payload");
  // Above what the thread fills, a way that has not written a register has nothing there that anybody could want.
  const std::string some="(W&f0.0) mov (8|M0) r9.0<1>:f 1.0:f\n"+add(90,9,9)+end;
  test_require(web(some,2,9).why.empty() && web(some,2,9).registers.size()==1,"a register no way has to have written");
  const std::string indirect=imm(4)+"(W) mov (1|M0) a0.0<1>:uw 128:uw\n(W) mov (8|M0) r8.0<1>:f r[a0.0]<1;1,0>:f\n"+
      add(90,4,4)+end;
  test_require(web(indirect,4,4).why=="read or written through a0","a0");
  const std::string ends=imm(127)+add(90,127,127)+end;
  test_require(web(ends,2,127).why=="goes out with the end message","the end message");
  // Lanes that wait keep it through the lines that they skip.
  const std::string parted=imm(60)+"(f0.0) goto (8|M0) LJoin LJoin\n"+imm(70)+add(71,70,70)+"LJoin:\njoin (8|M0) LNext\nLNext:\n"+
      add(80,60,60)+end;
  test_require(lines(web(parted,6,60).registers[0])=="1 2 3 4 5 6 ","a skipped stretch");
}
