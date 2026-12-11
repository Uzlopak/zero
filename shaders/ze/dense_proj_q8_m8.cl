// dense_proj_q8_m8: dense_proj_q8_m for up to 8 tokens (the same expressions in the same order, so each token's result is bit-identical); the verify trunk uses it above 4 tokens.
// dense_proj_q8 over m <= 8 tokens (the verify trunk): each panel's weights and scales are loaded once and
// multiplied into every token's sums with dense_proj_q8's own chain in its order, so each token's result is
// bit-identical to dense_proj_q8 run on it alone; that fixes the lane split and the subgroup of 16 too.
// x: m rows of k; y: m rows of n. As dense_proj_q8: one subgroup of 16 per two output rows, eight subgroups =
// 16 rows per group of 128; y[row] = sum over 16-byte int8 panels of dot(panel, x) * scale, one half scale per
// two consecutive panels. Weights: n rows of k int8 as words (panel * 4 + word); scales: one dword per two blocks.
// Sum of a value over the 16 lanes in the order Vulkan's subgroupAdd uses at subgroup 16 (the inclusive scan
// Mesa emits, read at lane 15): ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)).
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
#define R 1       // output rows per subgroup: eight rows per group of 128
#define TOKENS 8
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dense_proj_q8_m8(global const float4* x4, global const uint* q8_words, global const uint* q8_scales,
                            global float* y, uint k, uint n, uint m) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n || k % 32 != 0) return;
  const uint panels = k / 16;
  // One row at a time over the whole k loop: eight tokens' sums for two rows would not fit the registers of a subgroup of 16
  // (they spilled); each row's chain is independent, so its results are the same. The activations of the second row come
  // from cache.
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
  float sum[TOKENS];
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) sum[t] = 0.0f;
  #pragma nounroll
  for (uint q = lane; q < panels; q += 16) {
    // The last row of an odd n repeats the final row; only the stores are guarded.
    const uint panel = min(first + r, n - 1) * panels + q, block = panel / 2;
    const uint4 bits = vload4(panel, q8_words);
    const float scale = vload_half2(0, (global const half*)(q8_scales + block / 2))[block & 1];
    {
      #pragma unroll
      for (uint t = 0; t < TOKENS; ++t) {
        if (t >= m) break;
        global const float4* xt = x4 + (size_t)t * (k / 4);
        const float4 a0 = xt[q * 4], a1 = xt[q * 4 + 1], a2 = xt[q * 4 + 2], a3 = xt[q * 4 + 3];
        // Word 1 starts the chain, then words 0, 2, 3, each from byte 3 down to byte 0.
        // Signed bytes as they are: component 0 is byte 0, component 3 the top byte (>> 24).
        const float4 w0 = convert_float4(as_char4(bits.x)), w1 = convert_float4(as_char4(bits.y));
        const float4 w2 = convert_float4(as_char4(bits.z)), w3 = convert_float4(as_char4(bits.w));
        float product = w1.w * a1.w;
        product = fma(w1.z, a1.z, product);
        product = fma(w1.y, a1.y, product);
        product = fma(w1.x, a1.x, product);
        product = fma(w0.w, a0.w, product);
        product = fma(w0.z, a0.z, product);
        product = fma(w0.y, a0.y, product);
        product = fma(w0.x, a0.x, product);
        product = fma(w2.w, a2.w, product);
        product = fma(w2.z, a2.z, product);
        product = fma(w2.y, a2.y, product);
        product = fma(w2.x, a2.x, product);
        product = fma(w3.w, a3.w, product);
        product = fma(w3.z, a3.z, product);
        product = fma(w3.y, a3.y, product);
        product = fma(w3.x, a3.x, product);
        sum[t] = fma(product, scale, sum[t]);
      }
    }
  }
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) {
    if (t >= m) break;
    const float total = sum16(sum[t]);
    if (lane == 0 && first + r < n) y[(size_t)t * n + first + r] = total;
  }
  }
}
