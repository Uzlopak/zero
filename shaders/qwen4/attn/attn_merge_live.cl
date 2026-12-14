// ze-options:
// Prefill attention merge. Empty segments use their cached peak word instead of
// reading an unwritten channel value; the mask still produces exact +0.
// Grid (heads, tokens), 128 work-items, logical and native SIMD8. Buffers fit
// 32-bit surface offsets. Each query retains all 32 terms in the original order.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define MAX_SEGMENTS 32
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void attn_merge_live(global const float* partials, global const float* qg, global float* y, global const uint* step,
                       uint heads, uint width, uint segments) {
  const uint head = get_group_id(0), token = get_group_id(1), lane = get_sub_group_local_id();
  if (token >= step[1]) return;
  const uint query = token * heads + head, stride = width + 2, base = query * segments * stride;
  // Segment lane + 8j: the byte offset of its first value in partials (segments past the last repeat it),
  // its peak and sum, and `kept`, a mask that clears the values of an empty segment (peak -inf). Segments
  // past the last hold a -inf peak.
  uint start[4], kept[4];
  float peak[4], total[4];
  #pragma unroll
  for (uint j = 0; j < 4; ++j) {
    const uint s = lane + 8 * j, at = base + min(s, segments - 1) * stride;
    start[j] = 4 * at;
    const float p = partials[at + width];
    peak[j] = s < segments ? p : -INFINITY;
    total[j] = partials[at + width + 1];
    kept[j] = peak[j] == -INFINITY ? 0u : 0xFFFFFFFFu;
  }
  const float best = sub_group_reduce_max(fmax(fmax(peak[0], peak[1]), fmax(peak[2], peak[3])));
  float scale[4];
  #pragma unroll
  for (uint j = 0; j < 4; ++j) scale[j] = native_exp2((peak[j] - best) * 1.44269504f);
  // In segment order. A segment past the last needs no test: its scale is exp2(-inf) = 0, so it adds +0 to a
  // sum that starts at +0 and never falls below it (sums and scales are not negative), which changes no bit.
  float sum = 0.0f;
  #pragma unroll
  for (uint s = 0; s < MAX_SEGMENTS; ++s)
    sum = sum + sub_group_broadcast(total[s / 8], s % 8) * sub_group_broadcast(scale[s / 8], s % 8);
  global const uchar* bytes = (global const uchar*)partials;
  #pragma nounroll
  for (uint i = get_local_id(0); i < width; i += 128) {
    // Native lane l loads channel i for a live segment. Empty segments redirect
    // every lane to the peak word already cached by the metadata loads. Masking
    // it gives +0 without fetching the unused 256-channel plane.
    float part[MAX_SEGMENTS];
    #pragma unroll
    for (uint s = 0; s < MAX_SEGMENTS; ++s) {
      const uint mask = sub_group_broadcast(kept[s / 8], s % 8);
      const uint offset = mask ? 4 * i : 4 * width;
      const float value = *(global const float*)(bytes + sub_group_broadcast(start[s / 8], s % 8) + offset);
      part[s] = as_float(as_uint(value) & mask);
    }
    // In segment order. A segment past the last needs no test: its masked values and zero scale add +0, and
    // merged starts at +0 and is never -0 (round to nearest gives -0 only for -0 + -0), so no bit changes.
    float merged = 0.0f;
    #pragma unroll
    for (uint s = 0; s < MAX_SEGMENTS; ++s) merged = merged + part[s] * sub_group_broadcast(scale[s / 8], s % 8);
    const float g = qg[query * 2 * width + width + i];
    y[query * width + i] = merged * native_recip(sum) * native_recip(1.0f + native_exp2(g * -1.44269504f));
  }
}
