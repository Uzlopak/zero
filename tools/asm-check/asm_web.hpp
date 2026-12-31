#pragma once
#include "asm_a0.hpp"
#include "asm_uses.hpp"
#include <map>
#include <set>
#include <string>

namespace zero {
// One register of a value, as renaming by hand takes it.
struct AsmWebRegister {
  uint32_t reg=0;
  std::vector<bool> range;      // per instruction: it holds the value there, or a message is not done with it
  std::set<size_t> reads;       // the instructions that read the value in it
};
// Every write that one read of a register can get, every read of those writes, and so on; with the registers that a wide
// operand holds beside it. Renaming them all by one distance keeps the program what it is.
struct AsmWeb {
  std::vector<AsmWebRegister> registers;   // by register
  std::string why;                          // not empty: it cannot be moved, and why
};
class AsmWebs {
 public:
  // `payload` is the number of registers the thread start fills.
  [[nodiscard]] static Result<AsmWebs> build(const AsmProgram& program, const std::vector<AsmA0Reach>& reaches,
      uint32_t payload);
  // The web of what instruction `at` reads in register `reg`.
  [[nodiscard]] AsmWeb of(size_t at, uint32_t reg);

 private:
  // The reads and writes of one register: instruction (or the start) and a bit for each byte.
  struct Access { uint32_t bytes=0; bool kills=false, indirect=false; uint32_t first=0, last=0; };
  struct Register { std::map<size_t,Access> reads, writes; };
  struct Chains { std::map<size_t,std::set<size_t>> writes_of, reads_of; };
  explicit AsmWebs(const AsmProgram& program) : program_(&program) {}
  // Followed once a register.
  [[nodiscard]] const Chains& chains(uint32_t reg);
  [[nodiscard]] std::vector<bool> range(uint32_t reg, const std::set<size_t>& defs,
      const std::set<size_t>& uses) const;
  void in_flight(size_t at, bool result, std::vector<bool>& range) const;

  const AsmProgram* program_;
  uint32_t payload_=0;
  std::map<uint32_t,Register> registers_;
  std::map<uint32_t,Chains> chains_;
  std::vector<std::vector<size_t>> next_;
  std::vector<AsmSkip> skips_;
};
}
