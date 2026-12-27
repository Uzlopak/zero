#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
// The unit an instruction runs in. `other` is a mix whose unit the types do not tell; `none` waits by token (math) or is not in order.
enum class AsmUnit { integer, floating, other, none };
// A wait `X@n` for the n-th last instruction of a unit: X is I, F, A for all units, or 0 for the unit of the instruction itself.
struct AsmWait { char unit=0; uint32_t distance=0; };
enum class AsmKind { blank, boundary, opaque, instruction };
// One line of an Xe assembly file. Registers are byte addresses, 32 to a register, sorted. A boundary is a label or a jump.
// Opaque lines (messages, dpas, sync) give their wait only: their registers are not known here.
struct AsmLine {
  AsmKind kind=AsmKind::blank;
  AsmUnit unit=AsmUnit::none;
  AsmWait wait;
  std::vector<uint32_t> reads, writes;
  // The first and last register of each register source, in order; `banked` marks add, mul and mad.
  struct Source { uint32_t first=0, last=0; };
  std::vector<Source> sources;
  bool banked=false;
};
[[nodiscard]] Result<AsmLine> parse_asm_line(std::string_view text);
}
