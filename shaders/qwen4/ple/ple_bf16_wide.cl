// ple_bf16_batch with sixteen tokens per group, for prefill chunks of 16 and more: each weight row is streamed
// half as often, and every sum is bit-identical. One subgroup of 16 takes two rows and sixteen tokens.
// Grid: (m / 16, n / 16), so a slice of tokens shares each weight row tile while it is cached. k is a multiple of 16.
// The row and token pointers are set once and step by 16 values per iteration; the output by a row per token.
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define R 2
#define T 16
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void ple_bf16_wide(global const float* restrict x, global const ushort* restrict w, global float* restrict y,
                           uint m, uint k, uint n) {
  const uint first = (get_group_id(1) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  const uint token = get_group_id(0) * T;
  if (first >= n || token >= m) return;
  const uint live = min(m - token, (uint)T);
  global const ushort* rows[R];
  global const uint* values[T];  // tokens past the batch repeat its last; only the store is guarded
  float sum[R][T];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    rows[r] = w + (size_t)min(first + r, n - 1) * k;
    #pragma unroll
    for (uint t = 0; t < T; ++t) sum[r][t] = 0.0f;
  }
  #pragma unroll
  for (uint t = 0; t < T; ++t) values[t] = (global const uint*)x + (size_t)(token + min(t, live - 1)) * k;
  #pragma nounroll
  for (uint i = 0; i < k; i += 16) {
    float weight[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      weight[r] = as_float((uint)intel_sub_group_block_read_us(rows[r]) << 16);
      rows[r] += 16;
    }
    #pragma unroll
    for (uint t = 0; t < T; ++t) {
      const float a = as_float(intel_sub_group_block_read(values[t]));
      values[t] += 16;
      #pragma unroll
      for (uint r = 0; r < R; ++r) sum[r][t] = fma(weight[r], a, sum[r][t]);
    }
  }
  global float* out = y + (size_t)token * n + first;
  #pragma unroll
  for (uint t = 0; t < T; ++t, out += n)
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const float total = sub_group_reduce_add(sum[r][t]);
      if (lane == 0 && t < live && first + r < n) out[r] = total;
    }
}
