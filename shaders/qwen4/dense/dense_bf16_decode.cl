// y[row] = dot(w[row], x) for a BF16 matrix (the engram key and value projections). k is a multiple of 64.
// SIMD8, the Arc 140T's native width: one subgroup of 8 takes two rows and shares each load of x between
// them; sixteen subgroups, 32 rows per group of 128. A row is read in 64-value chunks of 128 bytes: lane l
// block-reads words l, l + 8, l + 16, l + 24 (word w holds values 2w and 2w + 1, the low half first), each
// read one contiguous 32-byte row across the eight lanes. dense_bf16_prefill, the prompt path, keeps the
// summation order of the former SIMD16 kernel; the two agree to rounding.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 2
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dense_bf16_decode(global const float* restrict x, global const ushort* restrict w, global float* restrict y, uint k, uint n) {
  const uint first = (get_group_id(0) * 16 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n) return;
  float sum[R];
  global const uint* rows[R];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {  // the second row of an odd n repeats the last; only the store is guarded
    sum[r] = 0.0f;
    rows[r] = (global const uint*)(w + (size_t)min(first + r, n - 1) * k);
  }
  // x for this lane: x[c * 64 + 16i + 2 * lane]; it and each row step by one chunk.
  global const float* xc = x + 2 * lane;
  #pragma unroll 1
  for (uint c = 0; c < k / 64; ++c, xc += 64) {
    // a[i]: x[c * 64 + 16i + 2 * lane], x[... + 1], the values of word l + 8i.
    float2 a[4];
    #pragma unroll
    for (uint i = 0; i < 4; ++i) a[i] = vload2(0, xc + 16 * i);
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const uint4 q = intel_sub_group_block_read4(rows[r]);
      rows[r] += 32;
      #pragma unroll
      for (uint i = 0; i < 4; ++i) {  // BF16 to FP32: the 16 bits become the high half
        sum[r] = fma(as_float(q[i] << 16), a[i].x, sum[r]);
        sum[r] = fma(as_float(q[i] & 0xffff0000u), a[i].y, sum[r]);
      }
    }
  }
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    const float total = sub_group_reduce_add(sum[r]);
    if (lane == 0 && first + r < n) y[first + r] = total;
  }
}
