// Exact logits of the rows the 2-bit draft screen ranks within `margin` of its best (port of shaders/qwen35_screen_rescore.comp);
// every other row is masked with -inf for the argmax that follows. One subgroup of 16 per output row, eight rows per workgroup
// of 128; lanes split the row's 16-weight int8 panels like dense_proj_q8, and the dot order follows what Vulkan's compiler emits.
// screen: the approximate scores of the screen kernel; best: its argmax (or -1 when it holds no finite score).
#pragma OPENCL FP_CONTRACT OFF
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void screen_rescore(global const float4* x4, global const uint* q8_words, global const uint* q8_scales, global float* y,
                           global const float* screen, global const int* best, uint k, uint n, float margin) {
  const uint row = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (row >= n) return;
  const int pick = best[0];
  if (pick < 0 || !(screen[row] >= screen[pick] - margin)) {
    if (lane == 0) y[row] = as_float(0xff800000u);
    return;
  }
  const uint panels = k / 16;
  float sum = 0.0f;
  #pragma nounroll
  for (uint q = lane; q < panels; q += 16) {
    const uint panel = row * panels + q, block = panel / 2;
    float product = 0.0f;
    #pragma unroll
    for (uint i = 0; i < 4; ++i) {
      const uint bits = q8_words[panel * 4 + i];
      const float4 activation = x4[q * 4 + i];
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
