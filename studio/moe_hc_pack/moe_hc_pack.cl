// ze-options:
// One group per token, with the same FP32 summation order as moe_sum followed
// by hc_pack. Each SIMD8 lane keeps 16 adjacent channels across four streams.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_hc_pack(global float* restrict x, global const float* restrict w,
                        global float* restrict packed, global float* restrict norms,
                        global const float* restrict shared, global const float* restrict low,
                        global const float* restrict gate, global const float* restrict experts,
                        global const float* restrict routes, float epsilon) {
  local float sums[4][16];
  const uint t = get_group_id(0), part = get_sub_group_id(), lane = get_sub_group_local_id();
  const uint first = part * 128;
  float16 mixed = vload16(lane, shared + t * 2048 + first) / (1.0f + exp(-gate[t * 16]));
  for (uint s = 0; s < 8; ++s) {
    const float16 y = vload16(lane, experts + (t * 8 + s) * 2048 + first);
    mixed = fma(y, (float16)routes[t * 16 + 8 + s], mixed);
  }
  for (uint stream = 0; stream < 4; ++stream) {
    const uint base = (4 * t + stream) * 2048 + first;
    const float injection = 2.0f / (1.0f + exp(-low[t * 260 + 256 + stream]));
    const float16 v = fma(mixed, (float16)injection, vload16(lane, x + base));
    vstore16(v, lane, x + base);
    // From 128 tokens, one group each, hc_down_prefill_long reads the residual itself: the copy is for hc_down_prefill alone.
    if (get_num_groups(0) < 128) {
      const float16 a = v * vload16(lane, w + stream * 2048 + first);
      for (uint j = 0; j < 16; ++j) packed[base + j * 8 + lane] = a[j];
    }
    const float sq = dot(v.s0123, v.s0123) + dot(v.s4567, v.s4567)
                   + dot(v.s89ab, v.s89ab) + dot(v.scdef, v.scdef);
    const float total = sub_group_reduce_add(sq);
    if (!lane) sums[stream][part] = total;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  // One native SIMD8 subgroup per stream reads 16 contiguous part sums.
  if (part < 4 && !lane) {
    float sum = 0.0f;
    for (uint p = 0; p < 16; ++p) sum += sums[part][p];
    norms[4 * t + part] = native_rsqrt(sum / 2048.0f + epsilon);
  }
}
