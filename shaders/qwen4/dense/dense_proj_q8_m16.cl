// ze-options:
// Sixteen complete tokens. SIMD8 lane l owns logical panels l and l+8.
// k is a multiple of 256 and n a multiple of 16.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dense_proj_q8_m16(global const float4* x4, global const uint* q8_words,
                              global const uint* q8_scales, global float* y, uint k, uint n) {
  const uint row = get_group_id(0) * 16 + get_sub_group_id();
  const uint lane = get_sub_group_local_id();
  float sum[16][2] = {0};
  const uint order[16] = {7,6,5,4,3,2,1,0,11,10,9,8,15,14,13,12};
  for (uint col = 0; col < k; col += 256) {
    for (uint side = 0; side < 2; ++side) {
      const uint start = col + (lane + side * 8) * 16;
      const uint offset = row * k + start;
      const char16 bytes = as_char16(vload4(offset / 16, q8_words));
      const float scale = vload_half(offset / 32, (global const half*)q8_scales);
      for (uint t = 0; t < 16; ++t) {
        const float16 x = vload16(0, (global const float*)x4 + t * k + start);
        float product = (float)bytes[7] * x[7];
        for (uint j = 1; j < 16; ++j) {
          const uint i = order[j];
          product = fma((float)bytes[i], x[i], product);
        }
        sum[t][side] = fma(product, scale, sum[t][side]);
      }
    }
  }
  for (uint t = 0; t < 16; ++t) {
    float partial[2];
    for (uint side = 0; side < 2; ++side) {
      float v = sum[t][side];
      for (uint step = 1; step <= 4; step *= 2)
        v += intel_sub_group_shuffle(v, lane ^ step);
      partial[side] = v;
    }
    if (!lane) y[t * n + row] = partial[0] + partial[1];
  }
}
