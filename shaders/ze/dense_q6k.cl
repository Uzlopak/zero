// Q6_K padded to 212 bytes: 128 low-nibble bytes, 64 bytes of top bit pairs, 16
// int8 scales (one per 16 values), d. In each half of 128 values, part p (32
// values) takes nibble p/2 of low bytes 32(p%2).., and bits 2p of the top bytes.
// One subgroup of 16 computes two output rows, which share the activations; 16 rows per
// workgroup of 128. A block holds 256 weights: each lane block-reads two of its 32 weight
// words (words lane and lane + 16) and one of its 16 top words, and shuffles the top words
// and the four scale words to the lanes that use them.
// weights: n rows of k/256 blocks. See src/qwen4_ze_dense.hpp.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 2
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dense_q6k(global const float* x, global const uchar* weights, global float* y, uint k, uint n) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint blocks = k / 256, part = lane / 8, at = 4 * (lane % 8);
  global const uchar* rows[R];
  float sum[R];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    rows[r] = weights + (size_t)min(first + r, n - 1) * blocks * 212;
    sum[r] = 0.0f;
  }
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b) {
    float4 a[4];
    #pragma unroll
    for (uint i = 0; i < 4; ++i)
      a[i] = vload4(0, x + b * 256 + (i / 2) * 128 + (part + 2 * (i & 1)) * 32 + at);
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      global const uchar* block = rows[r] + b * 212;
      const float d = vload_half(0, (global const half*)(block + 208));
      const uint2 words = intel_sub_group_block_read2((global const uint*)block);
      const uint tops = intel_sub_group_block_read((global const uint*)(block + 128));
      // Lanes 0-3 (and their repeats) hold the 16 scale bytes.
      const uint scales = *(global const uint*)(block + 192 + 4 * (lane & 3));
      #pragma unroll
      for (uint half_ = 0; half_ < 2; ++half_) {
        const uint bits = half_ ? words.y : words.x;
        const uint top = intel_sub_group_shuffle(tops, half_ * 8 + (lane & 7));
        const uint4 low = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
        const uint4 pairs = (uint4)(top, top >> 8, top >> 16, top >> 24);
        #pragma unroll
        for (uint upper = 0; upper < 2; ++upper) {
          const uint p = part + 2 * upper, index = half_ * 8 + p * 2 + at / 16;
          const uint4 q = ((upper ? low >> 4 : low) & 15u) | (((pairs >> (2 * p)) & 3u) << 4);
          const uint word = intel_sub_group_shuffle(scales, index / 4);
          const float scale = d * (float)as_char((uchar)(word >> (8 * (index & 3))));
          sum[r] = fma(dot(convert_float4(convert_int4(q) - 32), a[half_ * 2 + upper]), scale, sum[r]);
        }
      }
    }
  }
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    const float total = sub_group_reduce_add(sum[r]);
    if (lane == 0 && first + r < n) y[first + r] = total;
  }
}
