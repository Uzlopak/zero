// moe_iq4xs over m <= 2 tokens in one dispatch (the verify trunk): act[t][slot][r] = silu(gate_e[r] . x[t]) *
// (up_e[r] . x[t]) with e = routes[t][slot]. Grid (n / 16, m * used), 128 work-items; group y is token
// y / used's slot y % used. An expert both tokens route to is computed for both by token 0's group, from one
// read of its weights, and token 1's group for it leaves; about 3.5 of 8 experts are shared by consecutive
// tokens. Per token the arithmetic is moe_iq4xs's in its order, so every result is bit-identical to moe_iq4xs
// on that token alone. x: m rows of k; routes: m rows of 2 * used words (the expert ids, then the weights).
// weights: experts matrices of n rows of k/256 blocks of 136 bytes: d (half), 16 high scale bits (2 per
// sub-block), 4 bytes of low scale nibbles, then 128 bytes of nibbles. Sub-block j (32 values) owns bytes
// 16j..16j+15; byte t holds value t in its low nibble and value t + 16 in its high nibble.
// Lane l takes block words l + 8p (p = 0..3): sub-block j = l / 4 + 2p, bytes 4 * (l % 4) .. + 3.
// pairs[byte] holds the two codebook values of a byte as FP16 (exact: they are integers below 128), so one
// 4-byte SLM gather decodes two weights for both tokens.
// SiLU as swiglu.cl lowers it: g * rcp(1 + exp2(-g * log2 e)).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable

// The 16 codebook values as int8, four to a word.
float codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (float)(as_int(word << (24u - 8u * (i & 3u))) >> 24);
}

// One block of one row: its 256 weights against the lane's 32 values of x, for token a and (with both) b.
float2 block_dot(global const uchar* block, local const half2* pairs, const float4 first[2][4],
                 const float4 second[2][4], uint lane, bool both) {
  const float d = vload_half(0, (global const half*)block);
  const uint high = *(global const ushort*)(block + 2), low = *(global const uint*)(block + 4);
  const uint4 words = intel_sub_group_block_read4((global const uint*)(block + 8));
  float2 sum = 0.0f;
  #pragma unroll
  for (uint p = 0; p < 4; ++p) {
    const uint j = lane / 4 + 2 * p, bits = words[p];
    const uint scale = ((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4);
    const float2 e0 = convert_float2(pairs[bits & 255u]), e1 = convert_float2(pairs[(bits >> 8) & 255u]),
                 e2 = convert_float2(pairs[(bits >> 16) & 255u]), e3 = convert_float2(pairs[bits >> 24]);
    const float4 lo = (float4)(e0.x, e1.x, e2.x, e3.x), hi = (float4)(e0.y, e1.y, e2.y, e3.y);
    const float step = d * (float)((int)scale - 32);
    sum.x = fma(dot(lo, first[0][p]) + dot(hi, second[0][p]), step, sum.x);
    if (both) sum.y = fma(dot(lo, first[1][p]) + dot(hi, second[1][p]), step, sum.y);
  }
  return sum;
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_iq4xs_m(global const float* x, global const uchar* gate, global const uchar* up,
                        global const uint* routes, global float* act, uint k, uint n, uint used, uint m) {
  local half2 pairs[256];
  for (uint e = get_local_id(0); e < 256; e += 128) pairs[e] = convert_half2((float2)(codebook(e & 15u), codebook(e >> 4)));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint row = get_group_id(0) * 16 + get_sub_group_id(), lane = get_sub_group_local_id();
  const uint slot = get_group_id(1), t = slot / used, own = slot % used;
  const uint expert = routes[t * 2 * used + own];
  // The other token's slot with the same expert, if any.
  uint partner = used;
  if (m > 1)
    for (uint i = 0; i < used; ++i)
      if (routes[(1 - t) * 2 * used + i] == expert) partner = i;
  if (row >= n || (t == 1 && partner < used)) return;
  const bool both = t == 0 && partner < used;
  const uint blocks = k / 256;
  const size_t offset = ((size_t)expert * n + row) * blocks * 136;
  global const uchar* g = gate + offset;
  global const uchar* u = up + offset;
  global const float* xa = x + (size_t)t * k;
  global const float* xb = x + (size_t)k;
  float2 gs = 0.0f, us = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, g += 136, u += 136) {
    float4 first[2][4], second[2][4];
    #pragma unroll
    for (uint p = 0; p < 4; ++p) {
      const uint at = b * 256 + (lane / 4 + 2 * p) * 32 + 4 * (lane % 4);
      first[0][p] = vload4(0, xa + at);
      second[0][p] = vload4(0, xa + at + 16);
      first[1][p] = both ? vload4(0, xb + at) : (float4)(0.0f);
      second[1][p] = both ? vload4(0, xb + at + 16) : (float4)(0.0f);
    }
    gs += block_dot(g, pairs, first, second, lane, both);
    us += block_dot(u, pairs, first, second, lane, both);
  }
  const float ga = sub_group_reduce_add(gs.x), ua = sub_group_reduce_add(us.x);
  if (lane == 0) act[((size_t)t * used + own) * n + row] = ga * native_recip(1.0f + native_exp2(-ga * 1.44269504f)) * ua;
  if (both) {
    const float gb = sub_group_reduce_add(gs.y), ub = sub_group_reduce_add(us.y);
    if (lane == 0) act[((size_t)used + partner) * n + row] = gb * native_recip(1.0f + native_exp2(-gb * 1.44269504f)) * ub;
  }
}
