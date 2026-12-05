#include "kv_cache.hpp"
#include "model_weights.hpp"
#include "specialization_ids.hpp"
#include "gpu_state_lifecycle.hpp"
#include <algorithm>

namespace zero {
namespace {
Result<KvCacheLayout> geometry(uint32_t capacity, uint32_t heads, uint32_t dim, uint64_t limit) {
  if (!capacity || !heads || !dim) return failure("invalid FP32 KV cache geometry");
  // Bound descriptor bytes, host sizes and the shaders' 32-bit float indices.
  // Divide before multiplying so malformed dimensions cannot wrap a product.
  const uint64_t max_values=std::min({limit/sizeof(float),uint64_t(SIZE_MAX/sizeof(float)),uint64_t(UINT32_MAX)});
  if (heads>max_values/dim || capacity>max_values/(uint64_t(heads)*dim))
    return failure("FP32 KV cache exceeds buffer or shader index range");
  const uint64_t row_bytes=uint64_t(heads)*dim*sizeof(float);
  return KvCacheLayout{capacity,heads,dim,row_bytes,row_bytes*capacity};
}
}

Result<KvCacheLayout> plan_kv_cache(const ModelConfig& config, uint32_t physical,
    uint32_t positions, uint32_t batch, uint64_t limit) {
  if (physical>=config.attention.size() || !positions || !batch || batch>INKLING_MAX_PREFILL_BATCH)
    return failure("invalid KV cache layer, context or maximum batch");
  const auto& attention=config.attention[physical];
  if (attention.sliding && !config.window) return failure("invalid KV cache sliding window");
  // Reads finish before append. W+B-1 retains the oldest history needed after
  // rejecting a tentative batch; every graph sharing this bank uses this C.
  const auto capacity=attention.sliding
      ? uint32_t(std::min<uint64_t>(positions,uint64_t(config.window)+batch-1)) : positions;
  return geometry(capacity,attention.kv_heads,attention.dim,limit);
}

Result<KvCache> KvCache::create(VkDeviceContext& context, const KvCacheLayout& layout,bool defer_initialization) {
  ZERO_ASSIGN(checked,geometry(layout.capacity,layout.kv_heads,layout.head_dim,
      context.properties().limits.maxStorageBufferRange));
  if (checked!=layout) return failure("inconsistent FP32 KV cache layout");
  KvCache cache;
  cache.layout_=checked;
  ZERO_ASSIGN(keys,Buffer::host_uncached(context,checked.bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  cache.keys_=std::move(keys);
  ZERO_ASSIGN(values,Buffer::host_uncached(context,checked.bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  cache.values_=std::move(values);
  if (!defer_initialization) {
    ZERO_ASSIGN(lifecycle,GpuStateLifecycle::create(context,cache.clear_ranges()));
    ZERO_CHECK(lifecycle->clear());
  }
  return cache;
}
}
