// ze-options:
// Stateful addressing: every buffer this kernel touches is under 4 GB, and 32-bit surface offsets make its loads cheaper.
// FP32 projection of the rows the BF16 split could not represent (port of shaders/dense_prefill.comp, INKLING_DENSE_FP32_FALLBACK): the same
// arithmetic as dense_exact, but only for tokens whose flag word (the head of dense_pack's output) is set, and only those tokens are written.
// One subgroup of 16 per output row, eight rows per group of 128; one group per row block walks every token tile of four. step[1] = live tokens.
#pragma OPENCL FP_CONTRACT OFF
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dense_fallback(global const float4* x4, global const uint* q8_words, global const uint* q8_scales, global float* y,
                           global const uint* step, global const uint* flags, uint k, uint n) {
  const uint row = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  const uint tokens = step[1];
  if (row >= n) return;
  uint marked = 0;
  for (uint t = lane; t < tokens; t += 16) marked |= flags[t];
  if (sub_group_any(marked != 0) == 0) return;
  const uint panels = k / 16;
  #pragma nounroll
  for (uint token = 0; token < tokens; token += 4) {
    const uint count = min(4u, tokens - token);
    float sum[4] = {0.0f, 0.0f, 0.0f, 0.0f};
    bool needed = false;
    for (uint t = 0; t < count; ++t) needed = needed || flags[token + t] != 0;
    if (!needed) continue;
    #pragma nounroll
    for (uint panel = lane; panel < panels; panel += 16) {
      const uint index = row * panels + panel, block = index / 2;
      const float scale = vload_half2(0, (global const half*)(q8_scales + block / 2))[block & 1];
      uint4 packed = vload4(index, q8_words);
      #pragma unroll
      for (uint t = 0; t < 4; ++t) {
        if (t >= count || flags[token + t] == 0) continue;
        float dot_product = 0.0f;
        #pragma unroll
        for (uint w = 0; w < 4; ++w) {
          const uint bits = packed[w];
          const float4 a = x4[(token + t) * (k / 4) + panel * 4 + w];
          float p = dot_product;
          p = fma((float)((int)bits >> 24), a.w, p);
          p = fma((float)((int)(bits << 8) >> 24), a.z, p);
          p = fma((float)((int)(bits << 16) >> 24), a.y, p);
          dot_product = fma((float)((int)(bits << 24) >> 24), a.x, p);
        }
        sum[t] = fma(dot_product, scale, sum[t]);
      }
    }
    #pragma unroll
    for (uint t = 0; t < 4; ++t) {
      const float v = sum16(sum[t]);
      if (lane == 0 && t < count && flags[token + t] != 0) y[(token + t) * n + row] = v;
    }
  }
}
