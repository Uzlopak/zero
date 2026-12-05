#pragma once

#include "vk_buffer.hpp"
#include <array>

namespace zero {
struct ModelConfig;
struct GpuClearRange {
  const Buffer* buffer;
  uint64_t offset,bytes;
};

// FP32 rows use ((position % capacity) * kv_heads + head) * head_dim
// float indices. row_bytes covers all KV heads at one retained position.
struct KvCacheLayout {
  uint32_t capacity=0, kv_heads=0, head_dim=0;
  uint64_t row_bytes=0, bytes=0;
  bool operator==(const KvCacheLayout&) const = default;
};

[[nodiscard]] Result<KvCacheLayout> plan_kv_cache(const ModelConfig&, uint32_t physical_layer,
    uint32_t max_positions, uint32_t maximum_batch, uint64_t max_storage_bytes);

// Each logical layer visit owns distinct K/V buffers, even when weights repeat.
// Creation publishes zeroed FP32 state after a completed GPU clear. Bank owners
// may defer initialization until their checked bulk clear finishes. The state
// is GPU-owned, so it lives in uncached memory: GPU fills of host-cached memory
// ran at under half the bandwidth on Arc 140T.
class KvCache {
 public:
  [[nodiscard]] static Result<KvCache> create(VkDeviceContext&, const KvCacheLayout&,bool defer_initialization=false);
  const KvCacheLayout& layout() const { return layout_; }
  const Buffer& keys() const { return keys_; }
  const Buffer& values() const { return values_; }
  std::array<GpuClearRange,2> clear_ranges() const {
    return {{{&keys_,0,keys_.size()},{&values_,0,values_.size()}}};
  }
 private:
  KvCacheLayout layout_;
  Buffer keys_, values_;
};
}
