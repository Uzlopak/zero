#include "model_gpu.hpp"
#include "specialization_ids.hpp"

namespace zero {
Result<const Buffer*> ModelGpu::attention_decode(const Buffer& q, const Buffer& k, const Buffer& v,
    const Buffer& relative, const Buffer& bias, const Buffer& sink, ModelState& state,
    uint32_t physical, const Buffer* gate) {
  if (physical >= c_.attention.size()) return failure("invalid grouped decode GQA physical layer");
  const auto& a = c_.attention[physical];
  const auto& limits = ctx_.properties().limits;
  constexpr uint32_t width = INKLING_GQA_HEAD_WIDTH, stride = INKLING_GQA_PARTIAL_STRIDE;
  constexpr uint32_t slm = INKLING_GQA_GROUP_HEADS*(width/4)*16 +
      8*INKLING_GQA_GROUP_HEADS*INKLING_GQA_CHUNK*sizeof(float);
  if (m_ != 1 || a.dim != width || !a.kv_heads ||
      uint64_t(a.heads) != uint64_t(INKLING_GQA_GROUP_HEADS)*a.kv_heads ||
      a.kv_heads > limits.maxComputeWorkGroupCount[0] ||
      limits.maxComputeWorkGroupInvocations < 1024 || limits.maxComputeWorkGroupSize[0] < 1024 ||
      limits.maxComputeSharedMemorySize < slm)
    return failure("invalid grouped decode GQA dimensions or device limits");
  const auto& params = state.position;
  if (!params.handle() || !params.mapped() || params.size() < 6*sizeof(uint32_t))
    return failure("invalid grouped decode GQA parameters");
  const auto* p = params.data<uint32_t>();
  const uint32_t capacity = p[1], window = p[2], rw = p[3], extent = p[4], chunks = p[5];
  const uint64_t count = window ? std::min(capacity,window) : capacity;
  const uint64_t q_width = uint64_t(a.heads)*width, kv_width = uint64_t(a.kv_heads)*width;
  const uint64_t range = limits.maxStorageBufferRange, max_floats = range/sizeof(float);
  if (!capacity || !chunks || chunks < (count+INKLING_GQA_CHUNK-1)/INKLING_GQA_CHUNK ||
      capacity > max_floats/kv_width || uint64_t(a.heads)*chunks > max_floats/stride)
    return failure("invalid grouped decode GQA ring or chunk stride");
  const auto valid = [&](const Buffer& b, uint64_t values) {
    return b.handle() && b.size() <= range && values <= max_floats && b.size()/sizeof(float) >= values;
  };
  if (!valid(q,q_width) || !valid(k,kv_width) || !valid(v,kv_width) || !valid(sink,a.heads) ||
      !valid(relative,uint64_t(a.heads)*rw) || !valid(bias,uint64_t(rw)*extent) ||
      !valid(state.cache.keys(),uint64_t(capacity)*kv_width) || !valid(state.cache.values(),uint64_t(capacity)*kv_width) ||
      (gate && !valid(*gate,q_width)) || step_.size() < 2*sizeof(uint32_t))
    return failure("invalid grouped decode GQA buffer sizes");
  ZERO_ASSIGN(y_buffer, allocate(q_width));
  const auto& y = *y_buffer;
  // Preserve the old 130-float per-query/per-chunk SSBO layout and its fixed
  // parameter stride. Each KV-head workgroup owns all three query-head slices.
  ZERO_ASSIGN(scratch_buffer, allocate(uint64_t(a.heads)*chunks*stride));
  const auto& scratch = *scratch_buffer;
  // These five fields map through src/specialization_ids.hpp in vk_pipeline.cpp.
  // Mark both caches and scratch writable so KernelBatch retains surrounding hazards.
  ZERO_CHECK(batch_.add("gqa_decode","fused_gqa_decode",{1,width,a.heads,a.kv_heads,gate?1u:0u},{a.kv_heads,1,1},
      {{0,q},{1,k},{2,v},{3,y,true},{4,state.cache.keys(),true},{5,state.cache.values(),true},{6,relative},{7,bias},
       {8,sink},{9,scratch,true},{10,step_},{11,params},{12,gate?*gate:sink}}));
  return &y;
}
}
