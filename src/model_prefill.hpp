#pragma once
#include "specialization_ids.hpp"
#include "status.hpp"
#include <algorithm>

namespace zero {
struct PrefillChunk { size_t count; uint32_t width; };
// Wide full chunks share one graph; remainders use the eight-row graph or
// decode for a single token. Verifier widths are independent of this policy.
[[nodiscard]] inline Result<PrefillChunk> next_prefill_chunk(size_t remaining,bool packed) {
  if (!remaining) return failure("cannot schedule an empty prefill chunk");
  const uint32_t width=packed && remaining>=INKLING_EXPERT_PREFILL_BATCH ? INKLING_EXPERT_PREFILL_BATCH
      : remaining==1 ? 1u : INKLING_PREFILL_BATCH;
  return PrefillChunk{std::min<size_t>(remaining,width),width};
}
}
