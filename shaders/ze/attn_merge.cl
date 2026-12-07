// Joins qwen35_attn's key segments for one (query head, token) and applies the per-channel output gate
// (port of shaders/qwen35_attn_merge.comp). Grid (heads, tokens), 128 work-items per group, logical subgroup 16.
// A segment holds `width` values, then its peak and its sum; an empty segment has a -inf peak and zero sums.
// qg holds, per query, 2 * width floats (query then gate). Arithmetic as Vulkan lowers it: exp(x) = exp2(x * log2 e),
// a / b = a * rcp(b), sigmoid(g) = rcp(1 + exp2(-g * log2 e)). step = {position, tokens, epsilon, rope_base}.
// segments <= 32. The loads of all segments are issued together (indices past the last one repeat it and
// are skipped); the folds over the segments keep their order, as in the Vulkan shader.
#define MAX_SEGMENTS 32
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void attn_merge(global const float* partials, global const float* qg, global float* y, global const uint* step,
                       uint heads, uint width, uint segments) {
  const uint head = get_group_id(0), token = get_group_id(1);
  if (token >= step[1]) return;
  const uint query = token * heads + head, stride = width + 2, base = query * segments * stride;
  float peak[MAX_SEGMENTS], total[MAX_SEGMENTS];
  #pragma unroll
  for (uint s = 0; s < MAX_SEGMENTS; ++s) {
    const uint at = base + min(s, segments - 1) * stride + width;
    peak[s] = partials[at];
    total[s] = partials[at + 1];
  }
  float best = as_float(0xff800000u);
  #pragma unroll
  for (uint s = 0; s < MAX_SEGMENTS; ++s) best = s < segments ? fmax(best, peak[s]) : best;
  float scale[MAX_SEGMENTS], sum = 0.0f;
  #pragma unroll
  for (uint s = 0; s < MAX_SEGMENTS; ++s) {
    scale[s] = native_exp2((peak[s] - best) * 1.44269504f);
    sum = s < segments ? sum + total[s] * scale[s] : sum;
  }
  #pragma nounroll
  for (uint i = get_local_id(0); i < width; i += 128) {
    float part[MAX_SEGMENTS];
    #pragma unroll
    // An empty segment (peak -inf) need not have its sums written: it adds 0 * 0, as its zeros did.
    for (uint s = 0; s < MAX_SEGMENTS; ++s)
      part[s] = peak[s] == -INFINITY ? 0.0f : partials[base + min(s, segments - 1) * stride + i];
    float merged = 0.0f;
    #pragma unroll
    for (uint s = 0; s < MAX_SEGMENTS; ++s) merged = s < segments ? merged + part[s] * scale[s] : merged;
    const float g = qg[query * 2 * width + width + i];
    y[query * width + i] = merged * native_recip(sum) * native_recip(1.0f + native_exp2(g * -1.44269504f));
  }
}
