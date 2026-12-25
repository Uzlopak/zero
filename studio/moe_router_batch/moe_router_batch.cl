// y[token * stride + row] = dot(w[row], x[token]) in FP32: the expert router and the shared expert's
// gate over a batch, summing in the same order as moe_router_block. One subgroup of 16 takes two rows
// and eight tokens, so each row is read once per eight tokens. Grid: (n / 16, m / 8). k is a multiple of 16.
#define R 2
#define T 8
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void moe_router_batch(global const float* restrict x, global const float* restrict w, global float* restrict y,
                             uint m, uint k, uint n, uint stride) {
  // Bit 31 marks a matrix whose low FP32 words are all zero.
  const uint high = n >> 31;
  n &= 0x7fffffffu;
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  const uint token = get_group_id(1) * T;
  if (first >= n || token >= m) return;
  const uint live = min(m - token, (uint)T);
  global const uint* values = (global const uint*)x + (size_t)token * k;
  size_t rows[R];
  float sum[R][T];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    rows[r] = (size_t)min(first + r, n - 1) * k;
    #pragma unroll
    for (uint t = 0; t < T; ++t) sum[r][t] = 0.0f;
  }
  #pragma nounroll
  for (uint i = 0; i < k; i += 16) {
    float weight[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const size_t at = rows[r] + i;
      weight[r] = high ? as_float((uint)((global const ushort*)w)[at + lane] << 16)
                       : as_float(intel_sub_group_block_read((global const uint*)w + at));
    }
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
      if (lane == 0 && t < live && first + r < n) y[(size_t)(token + t) * stride + first + r] = total;
    }
}
