// ple_bf16 over a batch: y[token * n + row] = dot(w[row], x[token]) for BF16 w, summing in the order of
// the former SIMD16 ple_bf16 (the SIMD8 one agrees to rounding). One subgroup of 16 takes two rows and eight tokens, so a
// row is read once per eight tokens. Grid: (n / 16, m / 8). k is a multiple of 16.
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define R 2
#define T 8
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void ple_bf16_batch(global const float* restrict x, global const ushort* restrict w, global float* restrict y,
                           uint m, uint k, uint n) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  const uint token = get_group_id(1) * T;
  if (first >= n || token >= m) return;
  const uint live = min(m - token, (uint)T);
  global const uint* values = (global const uint*)x + (size_t)token * k;
  global const ushort* rows[R];
  float sum[R][T];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    rows[r] = w + (size_t)min(first + r, n - 1) * k;
    #pragma unroll
    for (uint t = 0; t < T; ++t) sum[r][t] = 0.0f;
  }
  #pragma nounroll
  for (uint i = 0; i < k; i += 16) {
    float weight[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) weight[r] = as_float((uint)intel_sub_group_block_read_us(rows[r] + i) << 16);
    #pragma unroll
    for (uint t = 0; t < T; ++t) {
      const float a = as_float(intel_sub_group_block_read(values + (size_t)min(t, live - 1) * k + i));
      #pragma unroll
      for (uint r = 0; r < R; ++r) sum[r][t] = fma(weight[r], a, sum[r][t]);
    }
  }
  #pragma unroll
  for (uint r = 0; r < R; ++r)
    #pragma unroll
    for (uint t = 0; t < T; ++t) {
      const float total = sub_group_reduce_add(sum[r][t]);
      if (lane == 0 && t < live && first + r < n) y[(size_t)(token + t) * n + first + r] = total;
    }
}
