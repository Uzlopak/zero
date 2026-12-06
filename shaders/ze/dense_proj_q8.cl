// Single-token Q8_0 projection (port of the Q8_0 path of shaders/dense_proj.comp, used for decode and the output head).
// One subgroup of 16 per output row, eight rows per group of 128; y[row] = sum over 16-byte int8 panels of dot(panel, x) * scale, where one
// half scale covers two consecutive panels. Weights: n rows of k int8 as words (panel * 4 + word); scales: one dword per two blocks.
// Sum of a value over the 16 lanes in the order Vulkan's subgroupAdd uses at subgroup 16 (the inclusive scan
// Mesa emits, read at lane 15): ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)).
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dense_proj_q8(global const float4* x4, global const uint* q8_words, global const uint* q8_scales, global float* y,
                          uint k, uint n) {
  const uint row = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (row >= n || k % 32 != 0) return;
  const uint panels = k / 16;
  float sum = 0.0f;
  #pragma nounroll
  for (uint q = lane; q < panels; q += 16) {
    const uint panel = row * panels + q, x_base = q * 4, block = panel / 2;
    // Word 1 starts the chain, then words 0, 2, 3, each from byte 3 down to byte 0 (the order the Vulkan compiler contracted).
    uint bits = q8_words[panel * 4 + 1];
    float4 activation = x4[x_base + 1];
    float product = (float)((int)bits >> 24) * activation.w;
    product = fma((float)((int)(bits << 8) >> 24), activation.z, product);
    product = fma((float)((int)(bits << 16) >> 24), activation.y, product);
    product = fma((float)((int)(bits << 24) >> 24), activation.x, product);
    #pragma unroll
    for (uint i = 0; i < 3; ++i) {
      const uint word = i == 0 ? 0 : i + 1;
      activation = x4[x_base + word];
      bits = q8_words[panel * 4 + word];
      product = fma((float)((int)bits >> 24), activation.w, product);
      product = fma((float)((int)(bits << 8) >> 24), activation.z, product);
      product = fma((float)((int)(bits << 16) >> 24), activation.y, product);
      product = fma((float)((int)(bits << 24) >> 24), activation.x, product);
    }
    const float scale = vload_half2(0, (global const half*)(q8_scales + block / 2))[block & 1];
    sum = fma(product, scale, sum);
  }
  sum = sum16(sum);
  if (lane == 0) y[row] = sum;
}
