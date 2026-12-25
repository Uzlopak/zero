// ze-options:
// One 128-thread workgroup per (token, stream). Store the FP32 product before RMS scaling.
// SIMD8 lane l owns channels 16*l..16*l+15 in each part. Transposing this 8x16 tile
// lets the projection load sixteen consecutive registers without a gather.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_pack(global float* restrict x, global const float* restrict w,
                        global float* restrict packed, global float* restrict norms,
                        global const float* restrict block, global const float* restrict low,
                        float epsilon, uint combine) {
  local float sums[16];
  const uint stream = get_group_id(0), part = get_sub_group_id(), lane = get_sub_group_local_id();
  const uint base = stream * 2048 + part * 128;
  float16 v = vload16(lane, x + base);
  if (combine) {
    const uint t = stream / 4;
    const float gate = 2.0f / (1.0f + exp(-low[t * 260 + 256 + stream % 4]));
    v = fma(vload16(lane, block + t * 2048 + part * 128), (float16)gate, v);
    vstore16(v, lane, x + base);
  }
  // From 128 tokens, 512 groups, hc_down_prefill_long reads the residual itself: the copy is for hc_down_prefill alone.
  if (get_num_groups(0) < 512) {
    const float16 a = v * vload16(lane, w + base % 8192);
    for (uint j = 0; j < 16; ++j) packed[base + j * 8 + lane] = a[j];
  }
  const float sq = dot(v.s0123, v.s0123) + dot(v.s4567, v.s4567) + dot(v.s89ab, v.s89ab) + dot(v.scdef, v.scdef);
  const float total = sub_group_reduce_add(sq);
  if (!lane) sums[part] = total;
  barrier(CLK_LOCAL_MEM_FENCE);
  if (!get_local_id(0)) {
    float sum = 0.0f;
    for (uint p = 0; p < 16; ++p) sum += sums[p];
    norms[stream] = native_rsqrt(sum / 2048.0f + epsilon);
  }
}
