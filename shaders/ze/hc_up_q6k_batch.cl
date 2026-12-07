// hc_up_q6k over a batch: y[token * ystride + row] = dot(Q6_K row, x + token * xstride), in the same
// order of operations, so the results are bit-identical. One subgroup of 16 takes 16 rows and eight
// tokens: a row's weights are decoded once and used for the eight tokens. Grid: (n / 128, m / 8).
// See hc_up_q6k.cl and dense_q6k.cl for the block layout and lane mapping.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 16
#define T 8
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_q6k_batch(global const float* restrict x, global const uchar* restrict weights, global float* restrict y,
                            uint m, uint n, uint xstride, uint ystride) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  const uint token = get_group_id(1) * T;
  if (first >= n || token >= m) return;
  const uint live = min(m - token, (uint)T), part = lane / 8, at = 4 * (lane % 8);
  #pragma nounroll
  for (uint r = 0; r < R; ++r) {
    global const uchar* block = weights + (size_t)min(first + r, n - 1) * 212;
    const float d = vload_half(0, (global const half*)(block + 208));
    const uint2 words = intel_sub_group_block_read2((global const uint*)block);
    const uint tops = intel_sub_group_block_read((global const uint*)(block + 128));
    const uchar16 scales = as_uchar16(vload4(0, (global const uint*)(block + 192)));
    float4 values[4];
    float scale[4];
    #pragma unroll
    for (uint half_ = 0; half_ < 2; ++half_) {
      const uint bits = half_ ? words.y : words.x;
      const uint top = intel_sub_group_shuffle(tops, half_ * 8 + (lane & 7));
      const uint4 low = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
      const uint4 pairs = (uint4)(top, top >> 8, top >> 16, top >> 24);
      #pragma unroll
      for (uint upper = 0; upper < 2; ++upper) {
        const uint p = part + 2 * upper;
        const uint4 q = ((upper ? low >> 4 : low) & 15u) | (((pairs >> (2 * p)) & 3u) << 4);
        values[2 * half_ + upper] = convert_float4(convert_int4(q) - 32);
        scale[2 * half_ + upper] = d * (float)as_char(((const uchar*)&scales)[half_ * 8 + p * 2 + at / 16]);
      }
    }
    #pragma nounroll
    for (uint t = 0; t < T; ++t) {
      global const float* row_x = x + (size_t)(token + min(t, live - 1)) * xstride;
      float sum = 0.0f;
      #pragma unroll
      for (uint i = 0; i < 4; ++i)
        sum = fma(dot(values[i], vload4(0, row_x + (i / 2) * 128 + (part + 2 * (i & 1)) * 32 + at)), scale[i], sum);
      const float total = sub_group_reduce_add(sum);
      if (lane == 0 && t < live && first + r < n) y[(size_t)(token + t) * ystride + first + r] = total;
    }
  }
}
