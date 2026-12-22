// ze-options:
// Exact MTP indexer projection for up to sixteen FP32 input rows, using A32 buffers below 4 GB.
// y[t][row] = dot(w[row], x[t]) for a BF16 matrix, each row's words read once
// and multiplied into every token's sum with ple_bf16's own chain in its order, so each token's result is bit-identical to
// ple_bf16 run on it alone. x: m rows of k; y: m rows of n. As ple_bf16: SIMD8, one subgroup of 8 takes two rows, sixteen
// subgroups 32 rows per group of 128; a row is read in 64-value chunks of 128 bytes, lane l block-reads words l, l + 8,
// l + 16, l + 24 (word w holds values 2w and 2w + 1, the low half first). k is a multiple of 64. Grid: (n + 31) / 32.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 2
#define TOKENS 16
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ple_bf16_m16(global const float* restrict x, global const ushort* restrict w, global float* restrict y, uint k, uint n,
                       uint m) {
  const uint first = (get_group_id(0) * 16 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n) return;
  float sum[TOKENS][R];
  global const uint* rows[R];
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t)
    #pragma unroll
    for (uint r = 0; r < R; ++r) sum[t][r] = 0.0f;
  #pragma unroll
  for (uint r = 0; r < R; ++r)  // the second row of an odd n repeats the last; only the store is guarded
    rows[r] = (global const uint*)(w + (size_t)min(first + r, n - 1) * k);
  // x for this lane: x[t][c * 64 + 16i + 2 * lane]; it and each row step by one chunk.
  global const float* xc = x + 2 * lane;
  #pragma unroll 1
  for (uint c = 0; c < k / 64; ++c, xc += 64) {
    uint4 q[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      q[r] = intel_sub_group_block_read4(rows[r]);
      rows[r] += 32;
    }
    #pragma unroll
    for (uint t = 0; t < TOKENS; ++t) {
      if (t >= m) break;
      float2 a[4];
      #pragma unroll
      for (uint i = 0; i < 4; ++i) a[i] = vload2(0, xc + (size_t)t * k + 16 * i);
      #pragma unroll
      for (uint r = 0; r < R; ++r)
        #pragma unroll
        for (uint i = 0; i < 4; ++i) {  // BF16 to FP32: the 16 bits become the high half
          sum[t][r] = fma(as_float(q[r][i] << 16), a[i].x, sum[t][r]);
          sum[t][r] = fma(as_float(q[r][i] & 0xffff0000u), a[i].y, sum[t][r]);
        }
    }
  }
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) {
    if (t >= m) break;
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const float total = sub_group_reduce_add(sum[t][r]);
      if (lane == 0 && first + r < n) y[(size_t)t * n + first + r] = total;
    }
  }
}
