// Eight-token variant of dense_exact, for the wide draft checks: batched Q8_0 projection in FP32 (port of shaders/dense_prefill.comp, INKLING_DENSE_PREFILL_SIMD): the "exact" path that checks drafts, so that
// One subgroup of 16 per output row, eight rows per workgroup of 128, eight tokens per
// group (grid ((n + 7) / 8, (m + 7) / 8)); each lane takes 16-weight panels (lane, lane + 16, ...), and a token's panel dot adds its four word dots
// in order into a zero start, then sum = fma(dot, scale, sum). Tokens beyond step[1] (the live count) are skipped.
// x: m rows of k floats; y: [token][n]. Weights/scales as dense_proj_q8.
#pragma OPENCL FP_CONTRACT OFF
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
#define TOKENS 8  // tokens per group; each token keeps its own summation chain, so any count gives the same bits per token
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dense_exact8(global const float4* x4, global const uint* q8_words, global const uint* q8_scales, global float* y,
                        global const uint* step, uint k, uint n) {
  const uint row = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  const uint token = get_group_id(1) * TOKENS, tokens = step[1];
  if (row >= n || token >= tokens) return;
  const uint count = min((uint)TOKENS, tokens - token), panels = k / 16;
  float sum[TOKENS];
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) sum[t] = 0.0f;
  #pragma nounroll
  for (uint panel = lane; panel < panels; panel += 16) {
    const uint index = row * panels + panel, block = index / 2;
    const float scale = vload_half2(0, (global const half*)(q8_scales + block / 2))[block & 1];
    uint4 packed = vload4(index, q8_words);
    float partial[TOKENS];
    #pragma unroll
    for (uint t = 0; t < TOKENS; ++t) partial[t] = 0.0f;
    #pragma unroll
    for (uint w = 0; w < 4; ++w) {
      const uint bits = packed[w];
      #pragma unroll
      for (uint t = 0; t < TOKENS; ++t) {
        if (t >= count) continue;  // uniform: the live count is per group
        const float4 a = x4[(token + t) * (k / 4) + panel * 4 + w];
        float p = partial[t];
        p = fma((float)((int)bits >> 24), a.w, p);
        p = fma((float)((int)(bits << 8) >> 24), a.z, p);
        p = fma((float)((int)(bits << 16) >> 24), a.y, p);
        partial[t] = fma((float)((int)(bits << 24) >> 24), a.x, p);
      }
    }
    #pragma unroll
    for (uint t = 0; t < TOKENS; ++t) sum[t] = fma(partial[t], scale, sum[t]);
  }
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) {
    const float v = sum16(sum[t]);
    if (lane == 0 && t < count) y[(token + t) * n + row] = v;
  }
}
