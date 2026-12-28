#pragma once
#include "asm_uses.hpp"
#include <map>
#include <unordered_map>

namespace zero {
// Sets of values, each held once: equal sets have equal numbers, so a state of thousands of bytes is a number for each.
class AsmValueSets {
 public:
  [[nodiscard]] uint32_t one(uint64_t value);
  [[nodiscard]] uint32_t join(uint32_t a, uint32_t b);
  [[nodiscard]] const std::vector<uint64_t>& values(uint32_t set) const { return *sets_[set]; }   // sorted

 private:
  uint32_t number(std::vector<uint64_t> values);
  std::map<std::vector<uint64_t>,uint32_t> numbers_;
  std::vector<const std::vector<uint64_t>*> sets_;
  std::unordered_map<uint64_t,uint32_t> ones_, joins_;
};

// A value is byte `v & 0xFFFF` of what matched instruction `v >> 16` wrote, or with kAsmStart the thread's first content
// of slot `v & (kAsmStart-1)`. A constant is one value wherever it is written: the instruction that stands for it, and
// the byte of one element.
inline constexpr uint64_t kAsmStart=1ull<<39;
inline constexpr size_t kAsmUnmatched=~size_t(0);
// One program as the values flow through it: `matched` numbers the instructions whose results are values of their own,
// kAsmUnmatched elsewhere; a `copy` passes the values of its source on.
struct AsmValueFlow {
  const AsmProgram& program;
  const std::vector<AsmUse>& uses;
  const std::vector<size_t>& matched;
  const std::vector<bool>& copy;
  // Of a `mov` of an immediate to every lane: the matched instruction that stands for its constant; else kAsmUnmatched.
  const std::vector<size_t>& constant;
};
// Of each matched instruction, for each of its sources by operand, the set of values of each byte. Each lane goes its own
// way, and `(W)` writes of a stretch a lane did not run can still reach its registers. `count` is the number of matched
// instructions. One no lane reaches has no sources.
[[nodiscard]] std::vector<std::map<uint32_t,std::vector<uint32_t>>> asm_source_values(const AsmValueFlow& flow, size_t count,
    AsmValueSets& sets);
}
