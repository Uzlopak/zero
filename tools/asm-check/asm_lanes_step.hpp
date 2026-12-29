#pragma once
#include "asm_program.hpp"
#include <array>
#include <cstdint>

namespace zero {
// What a register holds across the lanes: elements of `bytes` bytes that grow by `step` from one to the next, or
// (`pair`) qwords whose low dwords do.
enum class AsmLaneKind : uint8_t { unknown, lanes, pair };
struct AsmLane {
  AsmLaneKind kind=AsmLaneKind::unknown;
  uint8_t bytes=0;
  bool scaled=false;
  int64_t step=0;
  // The code shows that the progression of the register before does not run on into this one: it added another constant.
  bool gap=false;
  bool operator==(const AsmLane&) const=default;
};
struct AsmLanes { std::array<AsmLane,256> registers{}; };
// Where two ways meet, only what they agree on stays. Returns whether `into` lost something.
[[nodiscard]] bool asm_join(AsmLanes& into, const AsmLanes& from);
// One instruction's effect on the registers.
[[nodiscard]] Status asm_lanes_step(const AsmInstruction& instruction, AsmLanes& lanes);
}
