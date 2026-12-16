// ze-options:
// DFlash2 only. Each subgroup projects eight tokens onto two output rows. The
// released shapes have k divisible by 64 and n divisible by 16, with buffers under 4 GiB.
// A vector block read gives each logical SIMD16 lane columns lane + 16*j in the
// original FMA order. Arc executes SIMD8 natively. Only the final token tile can be short.
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define R 2
#define T 8
#define V 4
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dflash2_bf16(global const uint* restrict x, global const ushort* restrict w, global float* restrict y,
                          uint m, uint k, uint n) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R;
  const uint token = get_group_id(1) * T;
  const uint live = min(m - token, (uint)T);
  float sum[R][T] = {0};
  uint offsets[T];
  #pragma unroll
  for (uint t = 0; t < T; ++t) offsets[t] = (token + min(t, live - 1)) * k;
  #pragma nounroll
  for (uint i = 0; i < k; i += 16 * V) {
    float4 weights[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const ushort4 packed = intel_sub_group_block_read_us4(w + (first + r) * k + i);
      weights[r] = as_float4(convert_uint4(packed) << 16);
    }
    #pragma unroll
    for (uint t = 0; t < T; ++t) {
      const float4 a = as_float4(intel_sub_group_block_read4(x + offsets[t] + i));
      #pragma unroll
      for (uint j = 0; j < V; ++j)
        #pragma unroll
        for (uint r = 0; r < R; ++r) sum[r][t] = fma(weights[r][j], a[j], sum[r][t]);
    }
  }
  #pragma unroll
  for (uint t = 0; t < T; ++t)
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const float total = sub_group_reduce_add(sum[r][t]);
      if (get_sub_group_local_id() == 0 && t < live) y[(token + t) * n + first + r] = total;
    }
}
