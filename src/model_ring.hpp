#pragma once
#include "vk_buffer.hpp"
#include "specialization_ids.hpp"
#include <algorithm>

namespace zero {
// Every graph sharing history must use the allocation's frame count. Switching
// between M64, M8 and decode may change batch width, never the ring modulus.
[[nodiscard]] inline Result<uint32_t> model_ring_frames(const Buffer& state,uint32_t channels,
    uint32_t taps,uint32_t batch) {
  if (!state.handle() || !channels || !taps || !batch) return failure("invalid ShortConv ring shape");
  const uint64_t frames=state.size()/(uint64_t(channels)*sizeof(float));
  const uint64_t minimum=uint64_t(taps)-1+std::max<uint32_t>(INKLING_PREFILL_BATCH,batch);
  if (frames<minimum || frames>INKLING_DOWN_EPILOGUE_MASK) return failure("ShortConv ring capacity is out of range");
  return uint32_t(frames);
}
}
