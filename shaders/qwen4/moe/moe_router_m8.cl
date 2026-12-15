// moe_router_m8: moe_router_m for up to 8 tokens (the same expressions in the same order, so each token's result is bit-identical); the verify trunk uses it above 4 tokens.
// ze-options:
// Stateful addressing: x, w and y are each under 4 GB.
// y[t * stride + row] = dot(w[row], x[t]) in FP32 for m <= 8 tokens: the verify trunk's expert router and
// shared expert gate. moe_router_block's loop with the tokens inside it: one subgroup of 16 takes two rows,
// reads 128 values of each per step and applies them to every token, so each row is read once per call.
// Each lane sums its values i = lane, lane + 16, ... in order and the subgroup reduces as moe_router_block
// does, so every token's result equals moe_router_block's bit for bit. Grid: n / 16. k is a multiple of 16.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 2
#define TOKENS 8
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void moe_router_m8(global const float* restrict x, global const float* restrict w, global float* restrict y,
                         uint m, uint k, uint n, uint stride) {
  // Bit 31 marks a matrix whose low FP32 words are all zero.
  const uint high = n >> 31;
  n &= 0x7fffffffu;
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n) return;
  // Element offsets (32-bit, so the loads use the stateful 32-bit addressing): row r at rows[r], token t at
  // at + t * k.
  global const uint* values = (global const uint*)x;
  global const uint* weights = (global const uint*)w;
  uint at = 0;
  uint rows[R];
  float sum[R][TOKENS];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    rows[r] = min(first + r, n - 1) * k;
    #pragma unroll
    for (uint t = 0; t < TOKENS; ++t) sum[r][t] = 0.0f;
  }
  uint i = 0;
  #pragma nounroll
  for (; i + 128 <= k; i += 128) {
    float8 b[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      if (high) {
        global const ushort* words = (global const ushort*)w + rows[r] + lane;
        for (uint j = 0; j < 8; ++j) b[r][j] = as_float((uint)words[16*j] << 16);
      } else {
        b[r] = as_float8(intel_sub_group_block_read8(weights + rows[r]));
      }
      rows[r] += 128;
    }
    #pragma unroll
    for (uint t = 0; t < TOKENS; ++t) {
      if (t >= m) break;
      const float8 a = as_float8(intel_sub_group_block_read8(values + at + t * k));
      #pragma unroll
      for (uint j = 0; j < 8; ++j)
        #pragma unroll
        for (uint r = 0; r < R; ++r) sum[r][t] = fma(b[r][j], a[j], sum[r][t]);
    }
    at += 128;
  }
  #pragma nounroll
  for (; i < k; i += 16) {
    float b[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      b[r] = as_float(intel_sub_group_block_read(weights + rows[r]));
      rows[r] += 16;
    }
    #pragma unroll
    for (uint t = 0; t < TOKENS; ++t) {
      if (t >= m) break;
      const float a = as_float(intel_sub_group_block_read(values + at + t * k));
      #pragma unroll
      for (uint r = 0; r < R; ++r) sum[r][t] = fma(b[r], a, sum[r][t]);
    }
    at += 16;
  }
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) {
    if (t >= m) break;
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const float total = sub_group_reduce_add(sum[r][t]);
      if (lane == 0 && first + r < n) y[(size_t)t * stride + first + r] = total;
    }
  }
}
