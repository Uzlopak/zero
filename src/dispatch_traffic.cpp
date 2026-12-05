#include "dispatch_traffic.hpp"
#include "dispatch_traffic_internal.hpp"
#include <algorithm>
#include <limits>

namespace zero {
Result<std::optional<ModeledTraffic>> modeled_tensor_traffic(const RecordedDispatch& d,TrafficContext context) {
  if(d.indirect_buffer || d.workgroup[1]!=1 || d.workgroup[2]!=1) return std::optional<ModeledTraffic>{};
  if(d.shader.starts_with("qwen35_")) return traffic_detail::qwen35(d,context);
  if(d.shader=="dense_proj" || d.shader=="dense_prefill" || d.shader=="dense_prefill_simd" ||
      d.shader=="lm_head_q8" || d.shader=="lm_head_q8_decode" || d.shader=="lm_head_q8_staged") return traffic_detail::dense(d,context);
  if(d.shader=="fused_attention_proj" || d.shader=="fused_attention_proj_decode" ||
      d.shader=="fused_attention_proj_sliding_decode") return traffic_detail::attention(d,context);
  if(d.shader=="inkling_moe_gate" || d.shader=="inkling_moe_down" || d.shader=="inkling_moe_down_output" ||
      d.shader=="inkling_moe_down_decode" || d.shader=="inkling_moe_gate_decode" || d.shader=="inkling_moe_gate_virtual16" || d.shader=="inkling_moe_down_output_virtual16")
    return traffic_detail::moe(d,context);
  if (d.shader != "block_ops" || d.indirect_buffer || d.workgroup[1] != 1 || d.workgroup[2] != 1)
    return std::optional<ModeledTraffic>{};
  const uint32_t width = d.specialization[1], op = d.specialization[4];
  const bool rms = op == 0, binary = op == 2 || op == 6, copy = op == 7 || op == 10 || op == 11;
  if ((!rms && !binary && !copy) || !width || d.grid[2] != 1) return std::optional<ModeledTraffic>{};
  if (rms && d.grid[1] != 1) return std::optional<ModeledTraffic>{};
  if (!rms && uint64_t(d.grid[0])*d.workgroup[0] < width) return std::optional<ModeledTraffic>{};
  const uint64_t rows = rms ? d.grid[0] : d.grid[1];
  if (rows*width > std::numeric_limits<uint64_t>::max()/12) return failure("traffic model tensor size overflow");
  const uint64_t bytes = rows*width*sizeof(float);
  const auto capacity = [&](uint32_t binding) {
    const auto b = std::ranges::find(d.buffers,binding,&DispatchBufferUse::binding);
    return b == d.buffers.end() ? uint64_t{0} : b->bytes;
  };
  const bool weights = rms && d.specialization[3] == 1;
  // Masked column tails do not load tensors. These are algorithmic tensor
  // accesses (including repeated RMS input/weight reads), excluding tiny scalar
  // parameter and step descriptors. Aliased operands still have two accesses.
  if (capacity(0) < bytes || capacity(3) < bytes ||
      (binary && capacity(1) < bytes) || (weights && capacity(1) < uint64_t(width)*4))
    return failure("traffic model tensor is smaller than the shader access shape");
  ModeledTraffic model{bytes*(binary ? 2 : rms ? (weights ? 3 : 2) : 1),bytes,
      "shaders/block_ops.comp algorithmic tensor accesses; includes norm weights and repeated RMS reads; excludes scalar control"};
  return std::optional{std::move(model)};
}
}
