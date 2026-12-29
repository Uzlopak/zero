#pragma once
#include "asm_program.hpp"
#include "asm_units.hpp"
#include <array>
#include <optional>

namespace zero {
// What is known of every unit in the two threads of a fused pair: the bits that may differ between them, and the bits
// that may be 1 in either. A flag is one bit. a0 holds a 16-bit word a unit, and `floor` the least each word can hold:
// with `ones` as the most, that bounds the registers an operand read through a0 can reach. `stored`: a value or an
// address that differs was written through a0.
struct ThreadUnits {
  std::array<uint32_t,kUnits> differs{}, ones;
  std::array<uint32_t,16> floor{};
  bool stored=false;
  ThreadUnits() { ones.fill(~0u); }
  [[nodiscard]] bool operator[](uint32_t unit) const { return differs[unit]!=0; }
  void taint(uint32_t unit) { differs[unit]=ones[unit]=~0u; }
};
[[nodiscard]] inline bool asm_join(ThreadUnits& into, const ThreadUnits& from) {
  bool grew=false;
  for (size_t u=0;u<kUnits;++u) {
    const uint32_t differs=into.differs[u]|from.differs[u], ones=into.ones[u]|from.ones[u];
    grew|=differs!=into.differs[u] || ones!=into.ones[u];
    into.differs[u]=differs;
    into.ones[u]=ones;
  }
  if (from.stored && !into.stored) { into.stored=true; grew=true; }
  for (size_t w=0;w<into.floor.size();++w)
    if (from.floor[w]<into.floor[w]) { into.floor[w]=from.floor[w]; grew=true; }
  return grew;
}
// Applies an integer instruction bit by bit: mov, and, or, xor, shifts by a constant, add, add3, mul, mad, sel and cmp.
// False, with the state untouched, for every other instruction and operand.
[[nodiscard]] bool thread_values(const AsmInstruction& in, ThreadUnits& state);
}
