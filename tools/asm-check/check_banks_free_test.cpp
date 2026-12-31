#include "core/test_support.hpp"
#include "check_banks_free.hpp"
#include "check_banks.hpp"
#include <algorithm>
#include <string>
using namespace zero;

namespace {
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
std::string imm(uint32_t to) { return "(W) mov (8|M0) r"+std::to_string(to)+".0<1>:f 1.0:f\n"; }
std::string add(uint32_t to, uint32_t a, uint32_t b) {
  return "(W) add (8|M0) r"+std::to_string(to)+".0<1>:f r"+std::to_string(a)+".0<1;1,0>:f r"+std::to_string(b)+".0<1;1,0>:f\n";
}
std::string mad(uint32_t to, uint32_t a, uint32_t b, uint32_t c) {
  return "(W) mad (8|M0) r"+std::to_string(to)+".0<1>:f r"+std::to_string(a)+".0<1;0>:f r"+std::to_string(b)+".0<1;0>:f r"+
      std::to_string(c)+".0<1>:f\n";
}
std::string store(uint32_t data) {
  return "(W) send.slm (8|M0) null r20 r"+std::to_string(data)+":1 0x0 0x02000504 {$2}\nsync.allrd\n";
}
BankAdvice advise(const std::string& text, size_t line) {
  const auto program=test_value(parse_asm(text));
  auto advisor=test_value(BankAdvisor::build(program,AsmInfo{}));
  return test_value(advisor.advise(line));
}
BankMove move_of(const BankAdvice& advice, uint32_t reg) {
  const auto found=std::ranges::find(advice.moves,reg,&BankMove::reg);
  test_require(found!=advice.moves.end(),"a move for the register");
  return *found;
}
bool offers(const BankMove& move, uint32_t reg) { return std::ranges::contains(move.to,reg); }

void one_move() {
  // r6 is used later, r20 and r127 hold what the thread started with, r90 is written while r4 and r68 live.
  const std::string text=imm(4)+imm(68)+imm(6)+add(90,4,68)+store(90)+add(91,6,6)+store(91)+end;
  const auto advice=advise(text,4);
  const auto four=move_of(advice,4);
  test_require(offers(four,2) && offers(four,7) && !offers(four,6) && !offers(four,20) && !offers(four,127),"free registers");
  test_require(!offers(four,5) && !offers(four,69) && !offers(four,68),"the bank it would collide on again");
  test_require(!advice.both && !offers(four,4),"one move is enough");
  test_require(describe_advice(advice).starts_with("; clears it: r4 -> r0 r1 r2 r3 (+"),"in words");
}

void what_is_needed() {
  // A value carried round a loop, a load under way and a table that a0 reads are not free.
  const std::string loop=imm(4)+imm(68)+imm(10)+"LTop:\n"+add(90,4,68)+add(10,10,90)+"(W&f0.0) jmpi LTop\n"+store(10)+end;
  const auto carried=move_of(advise(loop,5),4);
  test_require(offers(carried,2) && !offers(carried,10) && !offers(carried,68),"a loop's sum");
  const std::string load="(W) send.ugm (1|M0) r30 r20 null:0 0x0 0x02100500 {$1}\n"+imm(4)+imm(68)+add(90,4,68)+store(90)+
      "sync.allwr\n"+add(91,30,30)+store(91)+end;
  test_require(!offers(move_of(advise(load,4),4),30),"a load under way");
  const std::string table=imm(40)+imm(4)+imm(68)+add(90,4,68)+
      "(W) mov (1|M0) a0.0<1>:uw 1280:uw\n(W) mov (8|M0) r91.0<1>:f r[a0.0]<1;1,0>:f\n"+store(90)+store(91)+end;
  const auto through=move_of(advise(table,4),4);
  test_require(offers(through,2) && !offers(through,40),"a register that a0 reads later");
}

void cannot() {
  const auto payload=advise(add(90,0,1)+store(90)+end,1);
  test_require(move_of(payload,1).to.empty() && move_of(payload,1).why=="holds what the thread started with","the payload");
  test_require(describe_advice(payload).starts_with("; no free register clears it (r0: holds what"),"in words");
}

void three_and_blocks() {
  // All three on one bank: no one move clears the instruction, two do.
  const std::string text=imm(25)+imm(89)+imm(24)+mad(90,25,89,24)+store(90)+end;
  const auto advice=advise(text,4);
  test_require(std::ranges::all_of(advice.moves,[](const BankMove& m) { return m.to.empty(); }) && advice.both,"two moves");
  const auto two=*advice.both;
  const auto moved=[&](uint32_t reg) { return reg==two.reg ? two.to : reg==two.second ? two.second_to : reg; };
  const auto program=test_value(parse_asm(text));
  auto sources=test_value(asm_access(program.code[3])).sources;
  test_require(bank_loss(sources,true)==168,"all three on one bank");
  for (auto& source:sources) source.first=source.last=moved(source.first);
  test_require(bank_loss(sources,true)==0,"and the instruction is clear of both");
  test_require(describe_advice(advice).starts_with("; no one move clears it, two do: r"),"in words");
  // Three registers of one parity.
  const auto parity=advise(imm(70)+imm(4)+imm(112)+mad(70,70,4,112)+store(70)+end,4);
  const auto odd=move_of(parity,4);
  test_require(!odd.to.empty() && std::ranges::all_of(odd.to,[](uint32_t r) { return r%2==1; }),"the other parity");
  // A payload of two registers moves as one, by an even distance.
  const std::string block=imm(4)+imm(5)+imm(68)+add(90,4,68)+
      "(W) send.slm (8|M0) null r20 r4:2 0x0 0x02000504 {$2}\nsync.allrd\n"+store(90)+end;
  const auto both=move_of(advise(block,4),4);
  test_require((both.registers==std::vector<uint32_t>{4,5}) && !both.to.empty() &&
      std::ranges::all_of(both.to,[](uint32_t r) { return r%2==0; }),"a block");
}

// A move that makes another line of the value collide is none.
void elsewhere() {
  const std::string text=imm(4)+imm(68)+imm(2)+add(90,4,68)+add(91,4,2)+store(90)+store(91)+end;
  const auto four=move_of(advise(text,4),4);
  test_require(offers(four,6) && !offers(four,3),"r3 would collide with r2 on the next line");
}
}

int main() {
  one_move();
  what_is_needed();
  cannot();
  three_and_blocks();
  elsewhere();
}
