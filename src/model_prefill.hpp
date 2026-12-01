#pragma once
#include "specialization_ids.hpp"
#include "status.hpp"
#include <algorithm>

namespace zero {
struct PrefillChunk { size_t count; uint32_t width; };
constexpr bool packed_prefill_width(uint32_t width) {
  return width>=INKLING_EXPERT_PREFILL_BATCH && width<=INKLING_MAX_PREFILL_BATCH &&
      width%INKLING_EXPERT_PREFILL_BATCH==0;
}
constexpr bool model_batch_width(uint32_t width) {
  return width==1 || width==4 || width==8 || packed_prefill_width(width);
}
// Wide full/partial chunks share one graph; <=8-token tails use M8 or decode.
// The original M64 policy retains M8 tails. Verifier widths are independent.
[[nodiscard]] inline Result<PrefillChunk> next_prefill_chunk(size_t remaining,bool packed,
    uint32_t maximum=INKLING_EXPERT_PREFILL_BATCH) {
  if (!remaining) return failure("cannot schedule an empty prefill chunk");
  if (!packed_prefill_width(maximum)) return failure("invalid prefill graph size");
  const uint32_t width=packed && maximum>INKLING_EXPERT_PREFILL_BATCH && remaining>8 ?
      maximum : packed && remaining>=INKLING_EXPERT_PREFILL_BATCH ? INKLING_EXPERT_PREFILL_BATCH
      : remaining==1 ? 1u : INKLING_PREFILL_BATCH;
  return PrefillChunk{std::min<size_t>(remaining,width),width};
}
}
