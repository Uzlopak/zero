// y = W x for prefill chunks: W is BF16 (n rows of k), x is FP32 (m tokens of k). A sum is sixteen fma chains, value i in chain i % 16.
// One subgroup of 8 takes eight rows by four tokens, so each loaded weight serves four tokens and each value eight rows.
// Grid: (m / 4, n / 64), group 64: the 64 rows of a group share its four tokens while they are cached. k is a multiple of 64.
// The assembly reads the BF16 weights in the multiply-add itself, which OpenCL C cannot express; here they are widened first.
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define R 8
#define T 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void dense_bf16_prefill(global const float* restrict x, global const ushort* restrict w, global float* restrict y,
                           uint m, uint k, uint n) {
  if (m == 0 || n == 0 || k < 64) return;
  const uint first = (get_group_id(1) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  const uint token = get_group_id(0) * T;
  float2 sum[R][T];  // the partials of lanes 0-7 and 8-15
  #pragma unroll
  for (uint r = 0; r < R; ++r)
    #pragma unroll
    for (uint t = 0; t < T; ++t) sum[r][t] = 0.0f;
  #pragma nounroll
  for (uint i = 0; i < k; i += 16) {
    float2 weight[R];  // rows and tokens past the end repeat the last; only the stores are guarded
    #pragma unroll
    for (uint r = 0; r < R; ++r)
      weight[r] = as_float2(convert_uint2(intel_sub_group_block_read_us2(w + (size_t)min(first + r, n - 1) * k + i)) << 16);
    #pragma unroll
    for (uint t = 0; t < T; ++t) {
      const float2 a = as_float2(intel_sub_group_block_read2((global const uint*)x + (size_t)min(token + t, m - 1) * k + i));
      #pragma unroll
      for (uint r = 0; r < R; ++r) sum[r][t] = fma(weight[r], a, sum[r][t]);
    }
  }
  #pragma unroll
  for (uint t = 0; t < T; ++t)
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const float total = sub_group_reduce_add(sum[r][t].s0 + sum[r][t].s1);
      if (lane == 0 && token + t < m && first + r < n) y[(size_t)(token + t) * n + first + r] = total;
    }
}
