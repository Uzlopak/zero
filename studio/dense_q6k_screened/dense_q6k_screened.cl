// dense_q6k for the draft head's screened greedy choice: row r is scored only when the 2-bit screen ranks it
// within `margin` of its best (screen[r] >= screen[best[0]] - margin); every other row's logit is -inf, as
// is every row's when best[0] < 0. A kept row runs dense_q6k's own code, so its logit equals the full head's.
// Q6_K padded to 212 bytes: 128 low-nibble bytes, 64 bytes of top bit pairs, 16 int8 scales (one per 16
// values), d. In each half h of 128 values, quarter p (32 values) takes the low nibbles (p = 0, 1) or the high
// nibbles (p = 2, 3) of bytes 64h + 32 (p % 2) .. + 31, and bits 2p, 2p + 1 of the top bytes 128 + 32h .. + 31.
// Native SIMD8: one subgroup per output row, 16 rows per workgroup of 128. Lane l takes bytes 4l..4l+3 of each
// 32-byte stretch: in half h, low words l (quarters 0 and 2) and l + 8 (quarters 1 and 3), top word l, and scale
// bytes 8h + l / 4 + 2p; so every lane reads its own weights and no value moves between lanes.
// weights: n rows of k/256 blocks. See src/layers/screen.hpp.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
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
kernel void dense_q6k_screened(global const float* x, global const uchar* weights, global float* y,
                               global const float* screen, global const int* best, uint k, uint n, float margin,
                               global ulong* raised) {
  const uint row = get_group_id(0) * 16 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (row >= n) return;
  const int pick = best[0];
  if (pick < 0 || !(screen[row] >= screen[pick] - margin)) {
    if (lane == 0) y[row] = as_float(0xff800000u);
    return;
  }
  const uint blocks = k / 256, shift = 8 * (lane / 4);
  global const uchar* block = weights + (size_t)row * blocks * 212;
  float sum = 0.0f;
  // x for this lane: block b's floats 32i + 4 * lane, at xb + 32i; xb steps by a block of 256.
  global const float* xb = x + 4 * lane;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 212, xb += 256) {
    float4 a[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) a[i] = vload4(0, xb + 32 * i);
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
      // Scale bytes 8h + l / 4 + 2p: bytes 0 and 2 (p = 0, 1) of word 2h, of word 2h + 1 (p = 2, 3), past l / 4.
      const uint s0 = h ? sc.z : sc.x, s1 = h ? sc.w : sc.y;
      const float4 scale = d * convert_float4((int4)(as_char((uchar)(s0 >> shift)), as_char((uchar)(s0 >> (shift + 16))),
                                                     as_char((uchar)(s1 >> shift)), as_char((uchar)(s1 >> (shift + 16)))));
      sum = fma(dot(convert_float4(as_char4(q.x)), a[4 * h]), scale.x, sum);
      sum = fma(dot(convert_float4(as_char4(q.y)), a[4 * h + 1]), scale.y, sum);
      sum = fma(dot(convert_float4(as_char4(q.z)), a[4 * h + 2]), scale.z, sum);
      sum = fma(dot(convert_float4(as_char4(q.w)), a[4 * h + 3]), scale.w, sum);
    }
  }
  const float total = sub_group_reduce_add(sum);
  if (lane == 0) { y[row] = total; raise_best(raised, total, row); }
}
