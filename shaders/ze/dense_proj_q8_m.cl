// dense_proj_q8 over m <= 4 tokens (the verify trunk): each panel's weights and scales are loaded once and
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
#define R 2       // output rows per subgroup
#define TOKENS 4
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dense_proj_q8_m(global const float4* x4, global const uint* q8_words, global const uint* q8_scales,
                            global float* y, uint k, uint n, uint m) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n || k % 32 != 0) return;
  const uint panels = k / 16;
  float sum[TOKENS][R];
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t)
    #pragma unroll
    for (uint r = 0; r < R; ++r) sum[t][r] = 0.0f;
  #pragma nounroll
  for (uint q = lane; q < panels; q += 16) {
    uint4 bits[R];
    float scale[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {  // the last row of an odd n repeats the final row; only the stores are guarded
      const uint panel = min(first + r, n - 1) * panels + q, block = panel / 2;
      bits[r] = vload4(panel, q8_words);
      scale[r] = vload_half2(0, (global const half*)(q8_scales + block / 2))[block & 1];
    }
    // Rows outer, tokens inner: one row's converted weights live at a time (both rows' spill); token t's 16
    // values of the panel come from cache for each row (the token count is uniform).
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      #pragma unroll
      for (uint t = 0; t < TOKENS; ++t) {
        if (t >= m) break;
        global const float4* xt = x4 + (size_t)t * (k / 4);
        const float4 a0 = xt[q * 4], a1 = xt[q * 4 + 1], a2 = xt[q * 4 + 2], a3 = xt[q * 4 + 3];
        // Word 1 starts the chain, then words 0, 2, 3, each from byte 3 down to byte 0.
        float product = (float)((int)bits[r].y >> 24) * a1.w;
        product = fma((float)((int)(bits[r].y << 8) >> 24), a1.z, product);
        product = fma((float)((int)(bits[r].y << 16) >> 24), a1.y, product);
        product = fma((float)((int)(bits[r].y << 24) >> 24), a1.x, product);
        product = fma((float)((int)bits[r].x >> 24), a0.w, product);
        product = fma((float)((int)(bits[r].x << 8) >> 24), a0.z, product);
        product = fma((float)((int)(bits[r].x << 16) >> 24), a0.y, product);
        product = fma((float)((int)(bits[r].x << 24) >> 24), a0.x, product);
        product = fma((float)((int)bits[r].z >> 24), a2.w, product);
        product = fma((float)((int)(bits[r].z << 8) >> 24), a2.z, product);
        product = fma((float)((int)(bits[r].z << 16) >> 24), a2.y, product);
        product = fma((float)((int)(bits[r].z << 24) >> 24), a2.x, product);
        product = fma((float)((int)bits[r].w >> 24), a3.w, product);
        product = fma((float)((int)(bits[r].w << 8) >> 24), a3.z, product);
        product = fma((float)((int)(bits[r].w << 16) >> 24), a3.y, product);
        product = fma((float)((int)(bits[r].w << 24) >> 24), a3.x, product);
        sum[t][r] = fma(product, scale[r], sum[t][r]);
      }
    }
  }
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) {
    if (t >= m) break;
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const float total = sum16(sum[t][r]);
      if (lane == 0 && first + r < n) y[(size_t)t * n + first + r] = total;
    }
  }
}
