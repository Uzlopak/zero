#pragma once
#include "asm_access.hpp"
#include "asm_info.hpp"
#include "asm_web.hpp"
#include <array>
#include <bitset>
#include <deque>
#include <optional>
#include <span>

namespace zero {
// What would clear a bank finding: a value of the instruction moved to registers that are free over its whole life.
struct BankMove {
  uint32_t reg=0;                      // the source register of the instruction
  std::vector<uint32_t> registers;     // all that move with it, by one distance
  std::vector<uint32_t> to;            // where `reg` may go
  std::string why;                     // and why nothing is listed
};
struct BankTwo { uint32_t reg=0, to=0, second=0, second_to=0; };
struct BankAdvice {
  std::vector<BankMove> moves;
  std::optional<BankTwo> both;         // where no one move clears the instruction
};
// A register is free where the map of --map shows '.': no value used later, none that waiting lanes or a loop keep, no
// message or load still at it, and no access through a0 that may reach it. A move never costs another line of the value
// more than it did. What is asked of a file is found out once: it has hundreds of findings on the same values.
class BankAdvisor {
 public:
  [[nodiscard]] static Result<BankAdvisor> build(const AsmProgram& program, const AsmInfo& info);
  [[nodiscard]] Result<BankAdvice> advise(size_t line);

 private:
  using Registers=std::bitset<256>;
  // What bank_loss asks about an instruction, and its answer as the program stands.
  struct Reader { std::vector<AsmAccess::Source> sources; bool parity=false; uint32_t loses=0; };
  // A value and what was found out about moving it. A register's bank follows from its number mod 32, so what the
  // value's readers lose follows from the distance of a move mod 32.
  struct Value {
    AsmWeb web;
    std::vector<int32_t> free;                    // the distances that land on free registers
    std::set<size_t> readers;
    std::array<std::optional<bool>,32> harmless;  // by distance mod 32: no reader loses more
  };
  struct Shift { const Value* value=nullptr; int32_t by=0; };
  // A value that can move, and the source register it was asked for.
  struct Moved { size_t value=0; uint32_t reg=0; };
  BankAdvisor(const AsmProgram& program, AsmWebs webs) : program_(&program), webs_(std::move(webs)) {}
  [[nodiscard]] size_t value(size_t at, uint32_t reg);
  [[nodiscard]] std::vector<int32_t> free_moves(const AsmWeb& web) const;
  [[nodiscard]] uint32_t loses(size_t at, std::span<const Shift> shifts) const;
  [[nodiscard]] bool harmless(Value& value, int32_t by) const;
  [[nodiscard]] std::optional<BankTwo> two(size_t at, const std::vector<Moved>& moved) const;

  const AsmProgram* program_;
  AsmWebs webs_;
  uint32_t grf_=0;
  std::vector<Registers> busy_;                   // per instruction, the registers that are not free
  std::vector<Reader> readers_;                   // one for each instruction
  std::deque<Value> values_;
  std::map<std::pair<size_t,uint32_t>,size_t> known_;   // the value an instruction reads in a register
  std::string refused_;                           // why nothing is advised in this program
};
// The advice as the end of a finding's message.
[[nodiscard]] std::string describe_advice(const BankAdvice& advice);
}
