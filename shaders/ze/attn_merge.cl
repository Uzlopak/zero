// ze-options:
// Stateful addressing: the partials, qg and y buffers are under 4 GB, so the 32 segment loads take 32-bit offsets.
// Joins qwen35_attn's key segments for one (query head, token) and applies the per-channel output gate
// (port of shaders/qwen35_attn_merge.comp). Grid (heads, tokens), 128 work-items per group, logical subgroup 16.
// A segment holds `width` values, then its peak and its sum; an empty segment has a -inf peak and zero sums.
// qg holds, per query, 2 * width floats (query then gate). Arithmetic as Vulkan lowers it: exp(x) = exp2(x * log2 e),
// a / b = a * rcp(b), sigmoid(g) = rcp(1 + exp2(-g * log2 e)). step = {position, tokens, epsilon, rope_base}.
// segments <= 32. The loads of all segments are issued together (indices past the last one repeat it and
// add +0); the folds over the segments keep their order, as in the Vulkan shader.
// Peaks, scales and the sum run across the subgroup: lane l takes segments l and l + 16 (two loads and two
// exp2 per lane rather than 32 on one lane). The max is exact in any order; the sum still adds the segments
// in order, each lane's values broadcast in turn.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define MAX_SEGMENTS 32
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void attn_merge(global const float* partials, global const float* qg, global float* y, global const uint* step,
                       uint heads, uint width, uint segments) {
  const uint head = get_group_id(0), token = get_group_id(1), lane = get_sub_group_local_id();
  if (token >= step[1]) return;
  const uint query = token * heads + head, stride = width + 2, base = query * segments * stride;
  // Segment lane + 16j: the byte offset of its first value in partials (segments past the last repeat it),
  // its peak and sum, and `kept`, a mask that clears the values of an empty segment (peak -inf). Segments
  // past the last hold a -inf peak.
  uint start[2], kept[2];
  float peak[2], total[2];
  #pragma unroll
  for (uint j = 0; j < 2; ++j) {
    const uint s = lane + 16 * j, at = base + min(s, segments - 1) * stride;
    start[j] = 4 * at;
    const float p = partials[at + width];
    peak[j] = s < segments ? p : -INFINITY;
    total[j] = partials[at + width + 1];
    kept[j] = peak[j] == -INFINITY ? 0u : 0xFFFFFFFFu;
  }
  const float best = sub_group_reduce_max(fmax(peak[0], peak[1]));
  float scale[2];
  #pragma unroll
  for (uint j = 0; j < 2; ++j) scale[j] = native_exp2((peak[j] - best) * 1.44269504f);
  // In segment order. A segment past the last needs no test: its scale is exp2(-inf) = 0, so it adds +0 to a
  // sum that starts at +0 and never falls below it (sums and scales are not negative), which changes no bit.
  float sum = 0.0f;
  #pragma unroll
  for (uint s = 0; s < MAX_SEGMENTS; ++s)
    sum = sum + sub_group_broadcast(total[s / 16], s % 16) * sub_group_broadcast(scale[s / 16], s % 16);
  global const uchar* bytes = (global const uchar*)partials;
  #pragma nounroll
  for (uint i = get_local_id(0); i < width; i += 128) {
    // Each segment's value i, loaded together. An empty segment (peak -inf) need not have its sums written:
    // its value is masked to +0, so it adds 0 * 0 as its zeros did, and no branch skips its load.
    float part[MAX_SEGMENTS];
    #pragma unroll
    for (uint s = 0; s < MAX_SEGMENTS; ++s) {
      const float value = *(global const float*)(bytes + sub_group_broadcast(start[s / 16], s % 16) + 4 * i);
      part[s] = as_float(as_uint(value) & sub_group_broadcast(kept[s / 16], s % 16));
    }
    // In segment order. A segment past the last needs no test: its masked values and zero scale add +0, and
    // merged starts at +0 and is never -0 (round to nearest gives -0 only for -0 + -0), so no bit changes.
    float merged = 0.0f;
    #pragma unroll
    for (uint s = 0; s < MAX_SEGMENTS; ++s) merged = merged + part[s] * sub_group_broadcast(scale[s / 16], s % 16);
    const float g = qg[query * 2 * width + width + i];
    y[query * width + i] = merged * native_recip(sum) * native_recip(1.0f + native_exp2(g * -1.44269504f));
  }
}
