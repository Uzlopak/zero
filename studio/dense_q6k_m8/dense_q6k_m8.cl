// Verification and DFlash2 share one Q6_K head for up to eight rows. Each row
// follows dense_q6k's accumulation order. x has m rows of k, y has m rows of n.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define TOKENS 8
// best takes the highest score as key << 32 | ~row: order_key() sorts like the floats, both zeros alike, NaN and +inf on top,
// and the lowest row wins a tie. head_choice clears it before and turns it into the token after.
#pragma OPENCL EXTENSION cl_khr_int64_base_atomics : enable
#pragma OPENCL EXTENSION cl_khr_int64_extended_atomics : enable
uint order_key(float score) {
  const uint bits = as_uint(score), magnitude = bits & 0x7fffffffu;
  if (magnitude > 0x7f800000u || bits == 0x7f800000u) return 0xffffffffu;
  return (int)bits < 0 ? 0u - bits : bits | 0x80000000u;
}
void raise_best(global ulong* best, float score, uint row) {
  atom_max((volatile global ulong*)best, (ulong)order_key(score) << 32 | (uint)~row);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dense_q6k_m8(global const float* x, global const uchar* weights, global float* y, uint k, uint n, uint m,
                         global ulong* best) {
  const uint row = get_group_id(0) * 16 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (row >= n) return;
  const uint blocks = k / 256, shift = 8 * (lane / 4);
  global const uchar* block = weights + (size_t)row * blocks * 212;
  float sum[TOKENS];
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) sum[t] = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 212) {
    const float d = vload_half(0, (global const half*)(block + 208));
    const uint4 sc = vload4(0, (global const uint*)(block + 192));
    #pragma unroll
    for (uint h = 0; h < 2; ++h) {
      const uint2 ql = intel_sub_group_block_read2((global const uint*)(block + 64 * h));
      const uint qh = intel_sub_group_block_read((global const uint*)(block + 128 + 32 * h));
      // Four 6-bit values per word, then (q + 96) ^ 128 per byte = q - 32 as int8 (no carry crosses a byte).
      const uint4 q = (((uint4)((ql.x & 0x0F0F0F0Fu) | ((qh << 4) & 0x30303030u),
                                (ql.y & 0x0F0F0F0Fu) | ((qh << 2) & 0x30303030u),
                                ((ql.x >> 4) & 0x0F0F0F0Fu) | (qh & 0x30303030u),
                                ((ql.y >> 4) & 0x0F0F0F0Fu) | ((qh >> 2) & 0x30303030u))) + 0x60606060u) ^ 0x80808080u;
      const uint s0 = h ? sc.z : sc.x, s1 = h ? sc.w : sc.y;
      const float4 scale = d * convert_float4((int4)(as_char((uchar)(s0 >> shift)), as_char((uchar)(s0 >> (shift + 16))),
                                                     as_char((uchar)(s1 >> shift)), as_char((uchar)(s1 >> (shift + 16)))));
      const float4 v0 = convert_float4(as_char4(q.x)), v1 = convert_float4(as_char4(q.y));
      const float4 v2 = convert_float4(as_char4(q.z)), v3 = convert_float4(as_char4(q.w));
      // Token t's activations of quarters 4h..4h+3, 4 * lane .. + 3 each (the token count is uniform).
      #pragma unroll
      for (uint t = 0; t < TOKENS; ++t) {
        if (t < m) {
          global const float* a = x + (size_t)t * k + b * 256 + 128 * h + 4 * lane;
          sum[t] = fma(dot(v0, vload4(0, a)), scale.x, sum[t]);
          sum[t] = fma(dot(v1, vload4(0, a + 32)), scale.y, sum[t]);
          sum[t] = fma(dot(v2, vload4(0, a + 64)), scale.z, sum[t]);
          sum[t] = fma(dot(v3, vload4(0, a + 96)), scale.w, sum[t]);
        }
      }
    }
  }
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) {
    if (t >= m) break;
    const float total = sub_group_reduce_add(sum[t]);
    if (lane == 0) { y[(size_t)t * n + row] = total; raise_best(best + t, total, row); }
  }
}
