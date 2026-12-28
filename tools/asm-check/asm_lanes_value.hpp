#pragma once
#include "asm_lanes_step.hpp"
#include <optional>

namespace zero {
// A value across the lanes: it grows by `step` a lane. `constant` is the number of an immediate.
struct AsmLaneValue {
  bool known=false, scaled=false;
  int64_t step=0;
  std::optional<int64_t> constant;
};
// What `count` lanes read of a source beside a destination of `width` bytes.
[[nodiscard]] Result<AsmLaneValue> asm_lane_source(const AsmOperand& operand, const AsmLanes& lanes, uint32_t count,
    uint32_t width);
[[nodiscard]] AsmLaneValue asm_lane_sum(const AsmLaneValue& a, const AsmLaneValue& b);
[[nodiscard]] AsmLaneValue asm_lane_product(const AsmLaneValue& a, const AsmLaneValue& b);
[[nodiscard]] AsmLaneValue asm_lane_shift(const AsmLaneValue& value, const AsmLaneValue& by);
}
