// The IQ4_XS gate and up projections of a Qwen4 mixture of experts for one token, joined by SiLU:
// act[slot][r] = silu(gate_e[r] . x) * (up_e[r] . x) with e = routes[slot]. Grid (n / 16, used), 128 work-items.
// Native SIMD8: one subgroup per row r reads its gate and its up row, so each x value is loaded once for both.
// weights: experts matrices of n rows of k/256 blocks of 136 bytes: d (half), 16 high scale bits (2 per
// sub-block), 4 bytes of low scale nibbles, then 128 bytes of nibbles. Sub-block j (32 values) owns bytes
// 16j..16j+15; byte t holds value t in its low nibble and value t + 16 in its high nibble.
// Lane l takes block words l + 8p (p = 0..3): sub-block j = l / 4 + 2p, bytes 4 * (l % 4) .. + 3.
// pairs[byte] holds the two codebook values of a byte as FP16 (exact: they are integers below 128), so one
// 4-byte SLM gather decodes two weights; half the SLM traffic of an FP32 pair.
// SiLU as swiglu.cl lowers it: g * rcp(1 + exp2(-g * log2 e)).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable

// The 16 codebook values as int8, four to a word.
float codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (float)(as_int(word << (24u - 8u * (i & 3u))) >> 24);
}

// One block of one row: its 256 weights against the lane's 32 values of x.
float block_dot(global const uchar* block, local const half2* pairs, const float4 first[4], const float4 second[4],
                uint lane) {
  const float d = vload_half(0, (global const half*)block);
  const uint high = *(global const ushort*)(block + 2), low = *(global const uint*)(block + 4);
  const uint4 words = intel_sub_group_block_read4((global const uint*)(block + 8));
  float sum = 0.0f;
  #pragma unroll
  for (uint p = 0; p < 4; ++p) {
    const uint j = lane / 4 + 2 * p, bits = words[p];
    const uint scale = ((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4);
    const float2 e0 = convert_float2(pairs[bits & 255u]), e1 = convert_float2(pairs[(bits >> 8) & 255u]),
                 e2 = convert_float2(pairs[(bits >> 16) & 255u]), e3 = convert_float2(pairs[bits >> 24]);
    const float part = dot((float4)(e0.x, e1.x, e2.x, e3.x), first[p]) + dot((float4)(e0.y, e1.y, e2.y, e3.y), second[p]);
    sum = fma(part, d * (float)((int)scale - 32), sum);
  }
  return sum;
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_iq4xs(global const float* x, global const uchar* gate, global const uchar* up, global const uint* routes,
                      global float* act, uint k, uint n) {
  local half2 pairs[256];
  for (uint e = get_local_id(0); e < 256; e += 128) pairs[e] = convert_half2((float2)(codebook(e & 15u), codebook(e >> 4)));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint row = get_group_id(0) * 16 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (row >= n) return;
  const uint blocks = k / 256, slot = get_group_id(1);
  const size_t offset = ((size_t)routes[slot] * n + row) * blocks * 136;
  global const uchar* g = gate + offset;
  global const uchar* u = up + offset;
  float gs = 0.0f, us = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, g += 136, u += 136) {
    float4 first[4], second[4];
    #pragma unroll
    for (uint p = 0; p < 4; ++p) {
      global const float* at = x + b * 256 + (lane / 4 + 2 * p) * 32 + 4 * (lane % 4);
      first[p] = vload4(0, at);
      second[p] = vload4(0, at + 16);
    }
    gs += block_dot(g, pairs, first, second, lane);
    us += block_dot(u, pairs, first, second, lane);
  }
  const float gt = sub_group_reduce_add(gs), ut = sub_group_reduce_add(us);
  if (lane == 0) act[(size_t)slot * n + row] = gt * native_recip(1.0f + native_exp2(-gt * 1.44269504f)) * ut;
}
