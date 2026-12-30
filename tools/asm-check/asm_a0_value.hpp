#pragma once
#include "asm_uses.hpp"
#include <cstdint>
#include <vector>

namespace zero {
// The bounds of what a word of a register or of a0 may hold, for the addresses a0 takes. A dword's value is held by
// its lower word, so that a counter may outgrow a word: the upper one is then `whole`.
inline constexpr int64_t kAsmUnbounded=int64_t(1)<<40;
struct AsmRange {
  int64_t lo=-kAsmUnbounded, hi=kAsmUnbounded;
  bool whole=false;
  bool operator==(const AsmRange&) const=default;
};
[[nodiscard]] AsmRange asm_range_join(const AsmRange& a, const AsmRange& b);
// Words are counted from the register file's first, 16 a register; a0's follow.
inline constexpr uint32_t kAsmWordAddress=256*16, kAsmWords=kAsmWordAddress+16;
// The words that are followed: `index` gives each its place in `values`, -1 the others, of which nothing is known.
struct AsmWords {
  const std::vector<int32_t>& index;
  std::vector<AsmRange>& values;
  [[nodiscard]] AsmRange get(uint32_t word) const;
  void set(uint32_t word, const AsmRange& value);
};
// What the followed words hold after the instruction. What it writes through a0 is not applied.
[[nodiscard]] Status asm_range_step(const AsmInstruction& in, const AsmUse& use, AsmWords words);
}
