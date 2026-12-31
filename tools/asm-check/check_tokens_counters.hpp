#pragma once
#include "asm_program.hpp"
#include "asm_uses.hpp"
#include <array>
#include <optional>

namespace zero {
// A scalar integer constant that the whole thread writes: where it lands in the register file and its bits.
struct AsmConstant { uint32_t at=0, bytes=0; uint64_t bits=0; };
[[nodiscard]] std::optional<AsmConstant> asm_constant(const AsmInstruction& in);
// `add x x k`, run by the whole thread: the value and k. A negative k counts only as a signed immediate.
struct AsmAdded { uint32_t at=0, bytes=0; bool sign=false; int64_t by=0; };
[[nodiscard]] std::optional<AsmAdded> asm_added(const AsmInstruction& in);
[[nodiscard]] std::optional<int64_t> asm_immediate(const AsmOperand& operand);
// For each instruction, the lowest byte of the register file its indirect destination may write: an address register
// that only starts at constants and grows stays at or above the lowest of them. UINT32_MAX without such a destination.
[[nodiscard]] std::vector<uint32_t> asm_indirect_floor(const AsmProgram& program);

// Counters whose bits a kernel tests, such as a loop round's parity, and that it starts at a constant: their exact
// values along a route, up to kTop, past which a value counts as unknown.
class AsmCounters {
 public:
  static constexpr size_t kCounters=4;
  using Values=std::array<uint8_t,kCounters>;   // value + 1, or 0 where unknown
  [[nodiscard]] static AsmCounters build(const AsmProgram& program, const std::vector<AsmUse>& uses);
  // Whether instruction `at` writes a counter.
  [[nodiscard]] bool writes(size_t at) const { return steps_[at].writes; }
  void written(Values& values, size_t at) const;
  // The flag value instruction `at` makes of a counter's bits, where the counter is known.
  [[nodiscard]] std::optional<bool> tested(const Values& values, size_t at) const;
  // The counter at `at` of the register file, `bytes` wide, where it is known.
  [[nodiscard]] std::optional<int64_t> value(const Values& values, uint32_t at, uint32_t bytes) const;

 private:
  static constexpr int64_t kTop=64;
  struct Counter { uint32_t at=0, bytes=0; };
  struct Step { uint8_t writes=0; int8_t counter=-1; bool add=false; int64_t value=0; };
  struct Test { int8_t counter=-1; bool negated=false; int64_t mask=0; };
  [[nodiscard]] int8_t find(uint32_t at, uint32_t bytes) const;
  std::vector<Counter> counters_;
  std::vector<Step> steps_;
  std::vector<Test> tests_;
};
}
