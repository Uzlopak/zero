// Joins qwen35_attn's key segments for one (query head, token) and applies the per-channel output gate
// (port of shaders/qwen35_attn_merge.comp). Grid (heads, tokens), 128 work-items per group, logical subgroup 16.
// A segment holds `width` values, then its peak and its sum; an empty segment has a -inf peak and zero sums.
// qg holds, per query, 2 * width floats (query then gate). Arithmetic as Vulkan lowers it: exp(x) = exp2(x * log2 e),
// a / b = a * rcp(b), sigmoid(g) = rcp(1 + exp2(-g * log2 e)). step = {position, tokens, epsilon, rope_base}.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void attn_merge(global const float* partials, global const float* qg, global float* y, global const uint* step,
                       uint heads, uint width, uint segments) {
  const uint head = get_group_id(0), token = get_group_id(1);
  if (token >= step[1]) return;
  const uint query = token * heads + head, stride = width + 2, base = query * segments * stride;
  float best = as_float(0xff800000u);
  #pragma nounroll
  for (uint s = 0; s < segments; ++s) best = fmax(best, partials[base + s * stride + width]);
  float sum = 0.0f;
  #pragma nounroll
  for (uint s = 0; s < segments; ++s)
    sum += partials[base + s * stride + width + 1] * native_exp2((partials[base + s * stride + width] - best) * 1.44269504f);
  #pragma nounroll
  for (uint i = get_local_id(0); i < width; i += 128) {
    float merged = 0.0f;
    #pragma nounroll
    for (uint s = 0; s < segments; ++s)
      merged += partials[base + s * stride + i] * native_exp2((partials[base + s * stride + width] - best) * 1.44269504f);
    const float g = qg[query * 2 * width + width + i];
    y[query * width + i] = merged * native_recip(sum) * native_recip(1.0f + native_exp2(g * -1.44269504f));
  }
}
