// y = W x for a Q6_K matrix one block (256 values) wide: the hyper-connection up projections.
// Blocks are padded to 212 bytes (see dense_q6k.cl for the layout and the lane mapping). One subgroup
// of 16 takes 16 rows, so its 16 values of x per lane are loaded once. 128 rows per group of 128.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 16
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_q6k(global const float* x, global const uchar* weights, global float* y, uint n) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint part = lane / 8, at = 4 * (lane % 8);
  float4 a[4];
  #pragma unroll
  for (uint half_ = 0; half_ < 2; ++half_)
    #pragma unroll
    for (uint upper = 0; upper < 2; ++upper)
      a[2 * half_ + upper] = vload4(0, x + half_ * 128 + (part + 2 * upper) * 32 + at);
  #pragma unroll 2
  for (uint r = 0; r < R; ++r) {
    global const uchar* block = weights + (size_t)min(first + r, n - 1) * 212;
    const float d = vload_half(0, (global const half*)(block + 208));
    const uint2 words = intel_sub_group_block_read2((global const uint*)block);
    const uint tops = intel_sub_group_block_read((global const uint*)(block + 128));
    // One load for the 16 scales: the same address on every lane.
    const uchar16 scales = as_uchar16(vload4(0, (global const uint*)(block + 192)));
    float sum = 0.0f;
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
        const float scale = d * (float)as_char(((const uchar*)&scales)[half_ * 8 + p * 2 + at / 16]);
        sum = fma(dot(convert_float4(convert_int4(q) - 32), a[2 * half_ + upper]), scale, sum);
      }
    }
    const float total = sub_group_reduce_add(sum);
    if (lane == 0 && first + r < n) y[first + r] = total;
  }
}
